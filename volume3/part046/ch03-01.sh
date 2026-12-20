# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 3: Deciding the Fields to Pass to the LLM
# Section: 3.1 Field Names in the Alert JSON
# Run on: VM 220
# Script 1 of chapter 3 in this part

echo "===== WAZUH ALERT JSON FIELD INVENTORY ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

top = Counter()
nested = Counter()
records = 0
invalid = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue
        try:
            obj = json.loads(line)
            records += 1

            for key, value in obj.items():
                top[key] += 1
                if isinstance(value, dict):
                    for child in value:
                        nested[f"{key}.{child}"] += 1
        except Exception:
            invalid += 1

print(f"RECORDS={records}")
print(f"INVALID_JSON={invalid}")

print("\nTOP_LEVEL_FIELD_NAMES:")
for key, count in sorted(top.items()):
    print(f"  {key}: {count}")

print("\nNESTED_FIELD_NAMES:")
for key, count in sorted(nested.items()):
    print(f"  {key}: {count}")

print("\nFIELD_VALUES_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
