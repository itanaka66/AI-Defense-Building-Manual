# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 3: Designing the Classification
# Section: 3.1 Tallying the Actual Groups
# Run on: VM 220
# Script 1 of chapter 3 in this part

echo "===== WAZUH CATEGORY MAPPING AGGREGATION ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

groups_count = Counter()
decoders = Counter()
locations = Counter()
missing_groups = 0
invalid_records = 0
records = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            alert = json.loads(line)
            records += 1
        except Exception:
            invalid_records += 1
            continue

        rule = alert.get("rule")
        if not isinstance(rule, dict):
            rule = {}

        groups = rule.get("groups")
        if isinstance(groups, list):
            for group in groups:
                if isinstance(group, str):
                    groups_count[group.strip().lower()] += 1
        else:
            missing_groups += 1

        decoder = alert.get("decoder")
        if isinstance(decoder, dict):
            name = decoder.get("name")
            if isinstance(name, str):
                decoders[name.strip().lower()] += 1

        location = alert.get("location")
        if isinstance(location, str):
            locations[location.strip().lower()] += 1

print(f"VALID_JSON_RECORDS={records}")
print(f"INVALID_JSON_RECORDS={invalid_records}")
print(f"RECORDS_WITHOUT_GROUPS={missing_groups}")

print("\n--- RULE GROUP COUNTS ---")
for name, count in groups_count.most_common():
    print(f"{name}: {count}")

print("\n--- DECODER NAME COUNTS ---")
for name, count in decoders.most_common():
    print(f"{name}: {count}")

print("\n--- LOCATION COUNTS (NAMES ONLY) ---")
for name, count in locations.most_common(30):
    print(f"{name}: {count}")

print("\nRAW_EVENT_CONTENT_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
