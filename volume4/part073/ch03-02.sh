# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 3: Adding the Three Fields
# Section: 3.2 The Conversion and Tests on VM 230
# Run on: VM 230
# Script 2 of chapter 3 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

"$ROOT/venv/bin/python" - <<'PY'
from pathlib import Path
import hashlib

path = Path("app/services/wazuh_relay.py")
source = path.read_text(encoding="utf-8")

old_extract = '''    agent_id = alert.get("agent.id")

    if not isinstance(timestamp, str) or not timestamp or len(timestamp) > 64:
'''
new_extract = '''    agent_id = alert.get("agent.id")
    agent_name = alert.get("agent.name")
    source_ip = alert.get("data.srcip")
    destination_ip = alert.get("data.dstip")

    if not isinstance(timestamp, str) or not timestamp or len(timestamp) > 64:
'''
old_agent_validation = '''    if agent_id is not None:
        if not isinstance(agent_id, str) or not re.fullmatch(r"[0-9]{1,16}", agent_id):
            raise ValueError("Invalid agent ID")

    if not isinstance(groups, list) or len(groups) > 32:
'''
new_agent_validation = '''    if agent_id is not None:
        if not isinstance(agent_id, str) or not re.fullmatch(r"[0-9]{1,16}", agent_id):
            raise ValueError("Invalid agent ID")

    if agent_name is not None:
        if (
            not isinstance(agent_name, str)
            or not agent_name
            or len(agent_name) > 128
        ):
            raise ValueError("Invalid agent name")

    if source_ip is not None and not isinstance(source_ip, str):
        raise ValueError("Invalid source IP")
    if destination_ip is not None and not isinstance(destination_ip, str):
        raise ValueError("Invalid destination IP")

    if not isinstance(groups, list) or len(groups) > 32:
'''
old_return = '''        agent_id=agent_id,
        event_category=category,
        event_summary=summary,
'''
new_return = '''        agent_id=agent_id,
        agent_name=agent_name,
        source_ip=source_ip,
        destination_ip=destination_ip,
        event_category=category,
        event_summary=summary,
'''

for label, old in (
    ("field extraction", old_extract),
    ("field validation", old_agent_validation),
    ("SecurityEvent mapping", old_return),
):
    if source.count(old) != 1:
        raise SystemExit(
            f"ABORT: expected one {label} anchor, found {source.count(old)}"
        )

updated = source.replace(old_extract, new_extract, 1)
updated = updated.replace(old_agent_validation, new_agent_validation, 1)
updated = updated.replace(old_return, new_return, 1)
compile(updated, str(path), "exec")
path.write_text(updated, encoding="utf-8")
print("WAZUH_RELAY_CONVERTER_UPDATED=YES")
print("CONVERTER_SHA256=" + hashlib.sha256(path.read_bytes()).hexdigest())

test_path = Path("tests/test_wazuh_relay.py")
if test_path.exists():
    raise SystemExit("ABORT: tests/test_wazuh_relay.py already exists")

test_source = '''import unittest
from datetime import datetime, timezone

from pydantic import ValidationError

from app.services.wazuh_relay import _convert_alert


def make_alert(**overrides):
    alert = {
        "timestamp": "2026-11-27T00:00:00+00:00",
        "rule.level": 8,
        "rule.id": "5710",
        "rule.description": "SSH authentication failure",
        "rule.groups": ["sshd"],
        "agent.id": "001",
    }
    alert.update(overrides)
    return alert


class TestWazuhRelayConversion(unittest.TestCase):
    def test_maps_agent_name_and_source_and_destination_ip(self):
        event = _convert_alert(make_alert(
            **{
                "agent.name": "worker-01",
                "data.srcip": "203.0.113.10",
                "data.dstip": "192.0.2.20",
            }
        ))
        self.assertEqual(event.agent_name, "worker-01")
        self.assertEqual(event.source_ip, "203.0.113.10")
        self.assertEqual(event.destination_ip, "192.0.2.20")
        self.assertEqual(event.agent_id, "001")
        self.assertEqual(event.source, "wazuh")

    def test_missing_optional_fields_remain_none(self):
        event = _convert_alert(make_alert())
        self.assertIsNone(event.agent_name)
        self.assertIsNone(event.source_ip)
        self.assertIsNone(event.destination_ip)

    def test_accepts_source_ip_without_destination_ip(self):
        event = _convert_alert(make_alert(**{"data.srcip": "198.51.100.7"}))
        self.assertEqual(event.source_ip, "198.51.100.7")
        self.assertIsNone(event.destination_ip)

    def test_rejects_invalid_source_ip(self):
        with self.assertRaises(ValidationError):
            _convert_alert(make_alert(**{"data.srcip": "not-an-ip"}))

    def test_rejects_invalid_destination_ip(self):
        with self.assertRaises(ValidationError):
            _convert_alert(make_alert(**{"data.dstip": "999.1.1.1"}))

    def test_rejects_non_string_ip(self):
        with self.assertRaises(ValueError):
            _convert_alert(make_alert(**{"data.srcip": 123}))

    def test_rejects_empty_agent_name(self):
        with self.assertRaises(ValueError):
            _convert_alert(make_alert(**{"agent.name": ""}))

    def test_rejects_overlong_agent_name(self):
        with self.assertRaises(ValueError):
            _convert_alert(make_alert(**{"agent.name": "a" * 129}))

    def test_preserves_existing_severity_mapping(self):
        event = _convert_alert(make_alert(**{"rule.level": 12}))
        self.assertEqual(event.severity, "high")
        self.assertEqual(
            event.observed_at,
            datetime(2026, 11, 27, tzinfo=timezone.utc),
        )


if __name__ == "__main__":
    unittest.main()
'''

compile(test_source, str(test_path), "exec")
test_path.write_text(test_source, encoding="utf-8")
print("NEW_TEST_FILE_CREATED=YES")
print("TEST_FILE_SHA256=" + hashlib.sha256(test_path.read_bytes()).hexdigest())
PY

echo
echo "===== 1. PYTHON SYNTAX CHECK ====="
"$ROOT/venv/bin/python" -m py_compile \
  app/services/wazuh_relay.py \
  tests/test_wazuh_relay.py

echo
echo "===== 2. TARGETED WAZUH RELAY TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_wazuh_relay -v

echo
echo "===== 3. FULL UNIT TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/wazuh_relay.py \
  tests/test_wazuh_relay.py

echo
echo "===== 5. SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-manager.service

echo
echo "===== VM230 WAZUH MAPPING CHANGE COMPLETE ====="
