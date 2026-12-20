# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 2: Fixing the Mismatch in the Input Passed to the AI
# Section: 2.3 Fixing and Testing
# Run on: VM 230
# Script 4 of chapter 2 in this part

ROOT=/opt/ai-defense-manager

python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-manager/app/services/ai_analysis.py")
s = p.read_text()
old = '''    if event.source == "wazuh":
        if event.event_category not in _ALLOWED_WAZUH_CATEGORIES:
            raise AIAnalysisError("Invalid Wazuh event category")
        if (
            event.agent_name is not None
            or event.source_ip is not None
            or event.destination_ip is not None
        ):
            raise AIAnalysisError(
                "Wazuh event contains prohibited identity or IP fields"
            )

'''
new = '''    if event.source == "wazuh":
        if event.event_category not in _ALLOWED_WAZUH_CATEGORIES:
            raise AIAnalysisError("Invalid Wazuh event category")

'''
if old not in s:
    raise SystemExit("Expected source block not found; no files changed")
s = s.replace(old, new, 1)
p.write_text(s)

q = Path("/opt/ai-defense-manager/tests/test_ai_analysis_payload.py")
if q.exists():
    raise SystemExit("Test file already exists; refusing to overwrite")

q.write_text('''import unittest

from app.schemas.security_event import SecurityEvent
from app.services.ai_analysis import AIAnalysisError, _build_event_payload


class TestAIAnalysisPayload(unittest.TestCase):
    def test_identity_fields_do_not_block_wazuh_payload(self):
        event = SecurityEvent(
            source="wazuh",
            severity="high",
            rule_id="5710",
            agent_id="001",
            agent_name="worker-01",
            source_ip="203.0.113.10",
            destination_ip="192.0.2.20",
            event_category="authentication",
            event_summary="SSH authentication failure",
        )

        payload = _build_event_payload(event)

        self.assertEqual(payload["event_category"], "authentication")
        self.assertNotIn("agent_name", payload)
        self.assertNotIn("agent_id", payload)
        self.assertNotIn("source_ip", payload)
        self.assertNotIn("destination_ip", payload)

    def test_ip_addresses_in_summary_are_redacted(self):
        event = SecurityEvent(
            source="wazuh",
            severity="medium",
            event_category="authentication",
            event_summary="Failed login from 203.0.113.10 to 2001:db8::1",
            agent_name="worker-01",
            source_ip="203.0.113.10",
            destination_ip="2001:db8::1",
        )

        payload = _build_event_payload(event)

        self.assertNotIn("203.0.113.10", payload["event_summary"])
        self.assertNotIn("2001:db8::1", payload["event_summary"])
        self.assertEqual(payload["event_summary"].count("[REDACTED_IP]"), 2)

    def test_rejects_unsupported_wazuh_category(self):
        event = SecurityEvent(
            source="wazuh",
            severity="low",
            event_category="unsupported-category",
            event_summary="Synthetic test event",
        )

        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_non_wazuh_event_keeps_existing_payload_behavior(self):
        event = SecurityEvent(
            source="prometheus",
            severity="low",
            event_category="authentication",
            event_summary="Synthetic test event",
            agent_name="worker-01",
        )

        payload = _build_event_payload(event)

        self.assertNotIn("agent_name", payload)
        self.assertEqual(payload["event_summary"], "Synthetic test event")


if __name__ == "__main__":
    unittest.main()
''')
print("APPROVED_FILES_UPDATED=2")
PY
WRITE_RC=$?
echo "WRITE_EXIT=$WRITE_RC"
[ "$WRITE_RC" -eq 0 ] || exit "$WRITE_RC"

echo
echo "===== 1. SYNTAX CHECK ====="
"$ROOT/venv/bin/python" -m py_compile \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/tests/test_ai_analysis_payload.py"
SYNTAX_RC=$?
echo "SYNTAX_EXIT=$SYNTAX_RC"

echo
echo "===== 2. TARGETED TESTS ====="
cd "$ROOT" || exit 1
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  test_ai_analysis_payload -v
TARGETED_RC=$?
echo "TARGETED_TEST_EXIT=$TARGETED_RC"

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_TEST_EXIT=$FULL_RC"

echo
echo "===== 4. FILE METADATA AND HASHES ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/tests/test_ai_analysis_payload.py"
sha256sum \
  "$ROOT/app/services/ai_analysis.py" \
  "$ROOT/tests/test_ai_analysis_payload.py"

echo
echo "===== 5. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== EXIT SUMMARY ====="
echo "SYNTAX_EXIT=$SYNTAX_RC"
echo "TARGETED_TEST_EXIT=$TARGETED_RC"
echo "FULL_TEST_EXIT=$FULL_RC"
