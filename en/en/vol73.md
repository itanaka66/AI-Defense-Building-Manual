---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 73: Testing Rejected Actions and Passing Source IPs Through"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 73 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 72 we built the defense decision into the analysis orchestration and made the API return it. Here we do the following.

1. Check with tests that a rejected action does not end up awaiting approval or executable, even if it contains an IP address or a TTL
2. Pass the Wazuh alert fields `agent.name` (agent name), `data.srcip` (source IP) and `data.dstip` (destination IP) from the Relay (VM 220) all the way to the `SecurityEvent` of the AI Defense Manager (VM 230)
3. Restart the Relay to apply the new fields, and try fetching them from VM 230

Even though `SecurityEvent` now holds IP addresses and the like, the fields passed to the LLM remain the allowlist decided in Parts 48 and 54 (they are not passed to the LLM).

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
  - **VM 220**: security-core (root)

# Chapter 1: Tests for Rejected Actions

## 1.1 How the Current Tests Are Built

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== TEST FILE: FIXTURES AND REJECTION TESTS ====="
sed -n '1,210p' tests/test_analysis_history_policy.py

echo
echo "===== TEST FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_analysis_history_policy.py
```

## 1.2 Adding Tests

We put the test IP address `203.0.113.10` and a TTL of `300` seconds into a rejected proposal, and check that even if the values remain in the history, both the proposal state and the approval decision stay `rejected`. Only `tests/test_analysis_history_policy.py` changes.

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== ADD REJECTED ACTION METADATA TEST ====="
"$ROOT/venv/bin/python" - <<'PY'
from pathlib import Path

path = Path("tests/test_analysis_history_policy.py")
source = path.read_text()

anchor = '\n\nif __name__ == "__main__":\n'
assert source.count(anchor) == 1, "Expected insertion point not found uniquely"

test = '''

    def test_rejected_action_metadata_never_becomes_executable(self):
        self.proposal.target_ip = "203.0.113.10"
        self.proposal.ttl_seconds = 300
        decision = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected this action",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]

        self.assertEqual(proposal["target_ip"], "203.0.113.10")
        self.assertEqual(proposal["ttl_seconds"], 300)
        self.assertEqual(proposal["status"], "rejected")
        self.assertEqual(proposal["requires_human_approval"], 1)
        self.assertEqual(approval["decision"], "rejected")
        self.assertNotEqual(proposal["status"], "pending")
        self.assertNotEqual(approval["decision"], "approved")
'''

path.write_text(source.replace(anchor, test + anchor))
PY

echo
echo "===== TARGETED HISTORY POLICY TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_analysis_history_policy -v

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== CHANGE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_analysis_history_policy.py

echo
echo "===== DIFF ====="
git diff -- tests/test_analysis_history_policy.py || true

echo
echo "REJECTED ACTION METADATA TEST COMPLETE"
```

| Item | Saved value |
|---|---|
| `action_proposals.status` | `rejected` |
| `requires_human_approval` | `1` |
| `action_approvals.decision` | `rejected` |

All 49 tests passed. An IP address or TTL remaining in the history is kept distinct from an action being executable.

> **Caution:** The current AI Defense Manager has no approval API, no processing that picks up approved actions, no blocking instructions to a firewall and no processing that executes actions. When an execution feature is built in the future, always require `status = 'pending'`, `decision = 'approved'` and completed human approval.

# Chapter 2: Finding Where the Source IP Is Dropped

## 2.1 The Conversion on VM 230

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== 1. WAZUH RELAY CONVERSION IMPLEMENTATION ====="
grep -n -A130 -B15 -E \
  '^def _convert_alert|^def _severity|^async def fetch_wazuh_events' \
  app/services/wazuh_relay.py

echo
echo "===== 2. SECURITY EVENT SCHEMA ====="
sed -n '1,240p' app/schemas/security_event.py

echo
echo "===== 3. WAZUH RELAY TEST INVENTORY ====="
find tests -maxdepth 1 -type f \
  -iname '*wazuh*' -printf '%f\n' | sort

echo
echo "===== 4. WAZUH FIELD EXTRACTION REFERENCES ====="
grep -RInE \
  --include='*.py' \
  'source_ip|destination_ip|agent_name|srcip|dstip|agent.*name|data\.src|data\.dst|full_log' \
  app/services app/schemas tests

echo
echo "===== 5. RELAY CONFIGURATION REFERENCES (VALUES OMITTED) ====="
grep -RInE \
  --include='*.py' \
  'WAZUH|wazuh|INDEXER|indexer|_source|fields' \
  app/services/wazuh_relay.py app/core

echo
echo "===== READ-ONLY WAZUH MAPPING REVIEW COMPLETE ====="
```

`_convert_alert()` on VM 230 did not extract `agent.name`, the source IP or the destination IP. On the other hand, `SecurityEvent` already has the fields `agent_name`, `source_ip` and `destination_ip`.

## 2.2 The Fields the Relay Allows

> **Run on: VM 220**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-relay
cd "$ROOT"

echo "===== 1. RELAY API ROUTE ====="
grep -n -A100 -B15 -E \
  'def do_GET|async def.*alerts|/v1/alerts|alerts' \
  relay.py

echo
echo "===== 2. ALERT NORMALIZATION REFERENCES ====="
grep -n -A100 -B15 -E \
  'rule\.level|rule\.groups|agent\.id|_source|srcip|dstip|agent.*name|timestamp' \
  relay.py

echo
echo "===== 3. RELAY PROJECT FILE INVENTORY ====="
find "$ROOT" -maxdepth 3 -type f \
  ! -path '*/__pycache__/*' \
  -printf '%p\n' | sort

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl is-active ai-defense-relay.service

echo
echo "===== RELAY MAPPING REVIEW COMPLETE ====="
```

The Relay's `ALLOWED_FIELDS` was limited to the following seven fields (Part 49).

```python
ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)
```

Fields not in this list are excluded from retrieval at the point of searching the Indexer. `sanitize_alert()` also returns only allowed fields. Fixing only VM 230 would not deliver the IP addresses, so we fix both VM 220 and VM 230.

## 2.3 Whether the Indexer Has the Fields

The Relay's credentials are passed only when the Relay service runs (systemd's `LoadCredential`). They are not visible from an ordinary root shell.

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. RELAY SYSTEMD UNIT FILE ====="
systemctl cat ai-defense-relay.service

echo
echo "===== 2. CREDENTIAL DIRECTIVE METADATA ====="
systemctl show ai-defense-relay.service \
  -p LoadCredential -p LoadCredentialEncrypted \
  -p User -p Group -p EnvironmentFiles \
  --no-pager

echo
echo "===== 3. SYSTEMD VERSION ====="
systemd --version | head -n 1

echo
echo "===== 4. RELAY SOURCE FIELD ALLOWLIST ====="
sed -n '18,30p' /opt/ai-defense-relay/relay.py

echo
echo "===== READ-ONLY CREDENTIAL CONFIGURATION REVIEW COMPLETE ====="
```

Using the same way of passing them, a temporary read-only process queries the Indexer and only counts whether the three fields exist in alerts from the last 7 days. Event bodies, IP addresses and credentials are not displayed.

> **Run on: VM 220**

```bash
set -euo pipefail

UNIT="ai-defense-indexer-field-check-$(date +%s)"

systemd-run \
  --quiet \
  --wait \
  --pipe \
  --collect \
  --unit="$UNIT" \
  --uid=ai-defense-relay \
  --property="LoadCredential=indexer-password:/etc/credstore/ai-defense-indexer-password" \
  --property="LoadCredential=indexer-ca:/etc/credstore/ai-defense-indexer-ca" \
  /opt/ai-defense-relay/venv/bin/python -c '
import os
import json
import ssl
import base64
import urllib.request
from pathlib import Path

directory = Path(os.environ["CREDENTIALS_DIRECTORY"])
password = (directory / "indexer-password").read_bytes().strip().decode()
ca = directory / "indexer-ca"

auth = base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

context = ssl.create_default_context(cafile=str(ca))
endpoint = "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search"

fields = ("agent.name", "data.srcip", "data.dstip")

print("===== INDEXER FIELD EXISTENCE CHECK: LAST 7 DAYS =====")

for field in fields:
    body = {
        "size": 1,
        "track_total_hits": False,
        "_source": [field],
        "query": {
            "bool": {
                "filter": [
                    {"range": {"timestamp": {"gte": "now-7d"}}},
                    {"exists": {"field": field}}
                ]
            }
        }
    }

    request = urllib.request.Request(
        endpoint,
        data=json.dumps(body).encode(),
        headers={
            "Authorization": "Basic " + auth,
            "Content-Type": "application/json",
            "Accept": "application/json"
        },
        method="POST"
    )

    try:
        with urllib.request.urlopen(
            request, context=context, timeout=10
        ) as response:
            result = json.loads(response.read(1024 * 1024))

        hits = result.get("hits", {}).get("hits", [])
        status = "PRESENT" if hits else "NOT_FOUND_IN_7D"
        print(field + ": " + status)

    except Exception as exc:
        print(field + ": QUERY_FAILED (" + type(exc).__name__ + ")")
        raise SystemExit(1)

print("===== FIELD CHECK COMPLETE =====")
'
```

| Field | Last 7 days | Handling |
|---|---|---|
| `agent.name` | `PRESENT` | add to what is retrieved |
| `data.srcip` | `PRESENT` | add to what is retrieved |
| `data.dstip` | `NOT FOUND` | add as an optional field (`None` when there is no value) |

# Chapter 3: Adding the Three Fields

The following three files change.

| Where | File | Contents |
|---|---|---|
| VM 220 | `/opt/ai-defense-relay/relay.py` | add the three to the allowed fields, and check the length of `agent.name` and the format of IP addresses |
| VM 230 | `app/services/wazuh_relay.py` | put the three fields into `SecurityEvent`; invalid IPs are rejected by the existing Pydantic validation |
| VM 230 | `tests/test_wazuh_relay.py` (new) | conversion of a correct IP and agent name, no destination IP, rejection of invalid values, compatibility of existing fields |

## 3.1 Fixing the Relay

> **Run on: VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

python3 - <<'PY'
from pathlib import Path
import hashlib
import ipaddress

path = Path("/opt/ai-defense-relay/relay.py")
source = path.read_text(encoding="utf-8")

old_import = "import re\n"
new_import = "import ipaddress\nimport re\n"

old_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)'''

new_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
    "agent.name",
    "data.srcip",
    "data.dstip",
)'''

old_decoder = '''        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value
'''

new_decoder = '''        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value

        elif field == "agent.name":
            if not isinstance(value, str) or not value or len(value) > 128:
                return None
            result[field] = value

        elif field in ("data.srcip", "data.dstip"):
            if not isinstance(value, str):
                return None
            try:
                result[field] = str(ipaddress.ip_address(value))
            except ValueError:
                return None
'''

for label, old in (
    ("import", old_import),
    ("allowlist", old_fields),
    ("decoder branch", old_decoder),
):
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: expected one {label} match, found {count}")

updated = source.replace(old_import, new_import, 1)
updated = updated.replace(old_fields, new_fields, 1)
updated = updated.replace(old_decoder, new_decoder, 1)

compile(updated, str(path), "exec")
path.write_text(updated, encoding="utf-8")

print("RELAY_SOURCE_UPDATED=YES")
print("PYTHON_COMPILE=PASS")
print("NEW_FIELDS=agent.name,data.srcip,data.dstip")
print("FILE_SHA256=" + hashlib.sha256(path.read_bytes()).hexdigest())
PY

echo
echo "===== RELAY CHANGE VERIFICATION ====="
grep -n -A12 'ALLOWED_FIELDS = (' relay.py
grep -n -A24 'elif field == "decoder.name"' relay.py
echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-relay.service
```

`agent.name`, `data.srcip` and `data.dstip` are now in the allowed fields, along with validation of the IP address format. The Relay service has not been restarted.

## 3.2 The Conversion and Tests on VM 230

> **Run on: VM 230**

```bash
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
```

| Item checked | Result |
|---|---|
| Conversion to `agent_name`, `source_ip` and `destination_ip` | done |
| New tests | 9 passed |
| All tests | 58 passed |
| Python syntax check | passed |
| `ai-defense-manager.service` | `active` (not restarted) |

# Chapter 4: Applying It to the Relay and Fetching

## 4.1 Differences from the Running Relay

> **Run on: VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. RELAY PYTHON SYNTAX CHECK ====="
venv/bin/python -m py_compile relay.py
echo "PYTHON_COMPILE=PASS"

echo
echo "===== 2. RELAY SOURCE HASH ====="
sha256sum relay.py

echo
echo "===== 3. SYSTEMD UNIT AND PROCESS METADATA ====="
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p ExecMainStartTimestamp \
  -p NRestarts --no-pager

PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ "$PID" -gt 0 ] && [ -r "/proc/$PID/cmdline" ]; then
  echo "RUNNING_PROCESS_CMDLINE:"
  tr '\0' ' ' < "/proc/$PID/cmdline"
  echo
  echo "RUNNING_PROCESS_START:"
  ps -p "$PID" -o lstart=,etime=
else
  echo "RUNNING_PROCESS_NOT_AVAILABLE"
fi

echo
echo "===== 4. SERVICE JOURNAL: RECENT STATUS ONLY ====="
journalctl -u ai-defense-relay.service -n 12 --no-pager \
  -o short-iso | sed -E \
  's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g'

echo
echo "===== 5. SERVICE STATE ====="
systemctl is-active ai-defense-relay.service

echo
echo "===== READ-ONLY RELAY VALIDATION COMPLETE ====="
```

The syntax check passed. The running Relay process was started before the source was changed, so the three new fields are not applied yet.

## 4.2 Restarting the Relay

> **Run on: VM 220**

```bash
set -euo pipefail

echo "===== 1. RESTART WAZUH RELAY ====="
systemctl restart ai-defense-relay.service

echo
echo "===== 2. SERVICE STATUS ====="
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID \
  -p NRestarts -p ExecMainStartTimestamp --no-pager

echo
echo "===== 3. LISTENING SOCKET ====="
ss -ltnp 'sport = :8765'

echo
echo "===== 4. STARTUP JOURNAL ====="
journalctl -u ai-defense-relay.service -n 8 --no-pager \
  -o short-iso

echo
echo "===== 5. RELAY SOURCE HASH ====="
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "===== RELAY RESTART VERIFICATION COMPLETE ====="
```

The restart finished and the PID changed to `210402`. The listener was not visible in `ss` right afterwards, so we check again.

> **Run on: VM 220**

```bash
set -u

echo "===== 1. PROCESS STATUS ====="
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
ps -p "$PID" -o pid=,stat=,etime=,comm=,args=

echo
echo "===== 2. LISTENING SOCKETS ====="
ss -ltnp | grep -E '(:8765[[:space:]]|State)' || true

echo
echo "===== 3. JOURNAL SINCE RESTART ====="
journalctl -u ai-defense-relay.service \
  --since "2026-11-26 23:53:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== 4. LOCAL HEALTH HTTP CHECK ====="
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\nCONNECT=%{time_connect}s\nTOTAL=%{time_total}s\n' \
  http://192.168.0.220:8765/health || true

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== DIAGNOSTIC COMPLETE ====="
```

We confirmed that it is listening on port 8765.

> **Caution:** Connecting to the Relay over HTTPS directly from VM 220 returns `403`. This is because the Relay requires both that the client IP is `ALLOWED_CLIENT` (`192.168.0.221` = VM 230) and a correct Bearer token (the same applies to `/health`). It is not a fault. Check from VM 230.

## 4.3 Fetching from VM 230

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. WAZUH RELAY CLIENT IMPLEMENTATION ====="
grep -nE '^(async def |def |class )|Authorization|Bearer|https?://|verify=|cert=|headers=|timeout=' \
  app/services/wazuh_relay.py \
  | sed -E 's/(Bearer[[:space:]]+)[^"'\'' ]+/\1[REDACTED]/g'

echo
echo "===== 2. RELAY SETTINGS REFERENCES ====="
grep -RInE 'WAZUH_RELAY|RELAY_URL|RELAY_TOKEN|relay.*token|relay.*url|wazuh.*relay' \
  app config \
  --include='*.py' --include='*.toml' --include='*.yaml' --include='*.yml' \
  | sed -E 's/(token|password|secret)([[:space:]]*=[[:space:]]*)[^, )]+/\1\2[REDACTED]/Ig' \
  | head -80

echo
echo "===== 3. SERVICE CREDENTIAL REFERENCES ====="
systemctl show ai-defense-manager.service \
  -p LoadCredential -p LoadCredentialEncrypted --no-pager

echo
echo "===== RELAY CLIENT DISCOVERY COMPLETE ====="
```

The destination is `https://192.168.0.220:8765/`, and the CA certificate and Bearer token are read from dedicated files. Instead of writing our own authentication processing, we use the existing `fetch_wazuh_events()`.

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. FETCH FUNCTION SIGNATURE ====="
sed -n '128,180p' app/services/wazuh_relay.py

echo
echo "===== 2. CREDENTIAL FILE METADATA ====="
for f in \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
do
  if [ -e "$f" ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s TYPE=%F' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "===== 3. SERVICE ACCOUNT ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ActiveState -p MainPID --no-pager

echo
echo "===== CREDENTIAL METADATA CHECK COMPLETE ====="
```

We fetch up to 100 events from the last 60 minutes. The only communication is an HTTPS GET to the Relay; there is no DB access or service restart.

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== VM230: READ-ONLY RELAY FIELD-FLOW TEST ====="

PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=60)

        print("RELAY_GET=SUCCESS")
        print(f"EVENT_COUNT={len(events)}")
        print(f"AGENT_NAME_PRESENT={sum(bool(e.agent_name) for e in events)}")
        print(f"SOURCE_IP_PRESENT={sum(bool(e.source_ip) for e in events)}")
        print(f"DESTINATION_IP_PRESENT={sum(bool(e.destination_ip) for e in events)}")
        print(f"EVENTS_WITH_ANY_NEW_FIELD={sum(bool(e.agent_name or e.source_ip or e.destination_ip) for e in events)}")

    except Exception as exc:
        print("RELAY_GET=FAILED")
        print(f"ERROR_TYPE={type(exc).__name__}")
        print(f"ERROR_MESSAGE={str(exc)[:300]}")

asyncio.run(main())
PY

echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-manager.service

echo
echo "===== RELAY FIELD-FLOW TEST COMPLETE ====="
```

The GET with TLS and authentication succeeded, but 0 events were fetched. We widen the period to 24 hours.

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== VM230: READ-ONLY RELAY FIELD-FLOW TEST (24H) ====="

PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=1440)

        print("RELAY_GET=SUCCESS")
        print("LOOKBACK_MINUTES=1440")
        print(f"EVENT_COUNT={len(events)}")
        print(f"AGENT_NAME_PRESENT={sum(bool(e.agent_name) for e in events)}")
        print(f"SOURCE_IP_PRESENT={sum(bool(e.source_ip) for e in events)}")
        print(f"DESTINATION_IP_PRESENT={sum(bool(e.destination_ip) for e in events)}")
        print(f"EVENTS_WITH_ANY_NEW_FIELD={sum(bool(e.agent_name or e.source_ip or e.destination_ip) for e in events)}")

    except Exception as exc:
        print("RELAY_GET=FAILED")
        print(f"ERROR_TYPE={type(exc).__name__}")
        print(f"ERROR_MESSAGE={str(exc)[:300]}")

asyncio.run(main())
PY

echo
echo "===== SERVICE STATE ====="
systemctl is-active ai-defense-manager.service
echo "===== TEST COMPLETE ====="
```

Even over 24 hours there were 0 events. Whether the three fields arrive with real events has not been confirmed yet. We investigate the cause in Part 74.

# Closing Notes

In Part 73 we added tests for rejected actions and made it possible to pass source IPs and the like from the Relay to VM 230.

| Item | Result |
|---|---|
| Rejected actions | stay `rejected` even with an IP and TTL (all 49 passed) |
| Relay | allows `agent.name`, `data.srcip` and `data.dstip` and checks their format; restarted to apply |
| VM 230 | converts the three fields into `SecurityEvent` (all 58 passed) |
| VM 230 to the Relay | fetching with TLS and Bearer authentication succeeded, but there were 0 events in the last 24 hours |

In the next part, Part 74, we investigate why there were 0 events.
