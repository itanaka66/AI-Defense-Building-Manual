# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.4 Reconciling Counts Between Wazuh and PostgreSQL
# Run on: security-core VM 220 (root)
# Script 10 of chapter 10 in this part

python3 - <<'PY'
import json
from datetime import datetime, timezone

path = "/var/ossec/logs/alerts/alerts.json"
start = datetime(2026, 11, 18, 11, 0, 59, tzinfo=timezone.utc)

total = 0
matched = 0
invalid = 0
missing_timestamp = 0

with open(path, "rb") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            obj = json.loads(line)
            total += 1
            value = obj.get("timestamp")

            if not isinstance(value, str):
                missing_timestamp += 1
                continue

            ts = datetime.fromisoformat(value.replace("Z", "+00:00"))

            if ts.tzinfo is None:
                continue

            if ts.astimezone(timezone.utc) >= start:
                matched += 1

        except (json.JSONDecodeError, UnicodeDecodeError, ValueError):
            invalid += 1

print("total_records:", total)
print("records_since_2026-11-18_11:00:59_UTC:", matched)
print("missing_timestamp:", missing_timestamp)
print("invalid_records:", invalid)
PY
