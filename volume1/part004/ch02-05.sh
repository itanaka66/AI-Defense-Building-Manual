# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 2: The Test Copy and Stronger Input Validation
# Section: 2.4 Checking Compatibility with Real Alerts
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

python3 - <<'PY'
import sys
import json
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location(
    "collector_test",
    "/tmp/wazuh-collector-hardening-test.py",
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

path = Path("/var/ossec/logs/alerts/alerts.json")

total = 0
accepted = 0
rejected = 0
invalid_json = 0

with path.open("rb") as f:
    for line in f:
        if not line.endswith(b"\n"):
            continue

        total += 1

        try:
            alert = json.loads(line)
        except (json.JSONDecodeError, UnicodeDecodeError):
            invalid_json += 1
            continue

        if module.extract_event(alert) is None:
            rejected += 1
        else:
            accepted += 1

print("Total complete lines:", total)
print("Accepted:", accepted)
print("Rejected:", rejected)
print("Invalid JSON:", invalid_json)
print("Accounting:", accepted + rejected + invalid_json)

if total != accepted + rejected + invalid_json:
    sys.exit("ACCOUNTING ERROR")

print("READ-ONLY COMPATIBILITY TEST: PASS")
PY
