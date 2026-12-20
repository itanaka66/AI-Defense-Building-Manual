# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.4 Reconciling Counts Between Wazuh and PostgreSQL
# Run on: security-core VM 220 (root)
# Script 9 of chapter 10 in this part

python3 - <<'PY'
import json

path = "/var/ossec/logs/alerts/alerts.json"
count = 0
invalid = 0

with open(path, "rb") as f:
    for line in f:
        if not line.strip():
            continue
        try:
            json.loads(line)
            count += 1
        except (json.JSONDecodeError, UnicodeDecodeError):
            invalid += 1

print("valid_json_records:", count)
print("invalid_records:", invalid)
PY
