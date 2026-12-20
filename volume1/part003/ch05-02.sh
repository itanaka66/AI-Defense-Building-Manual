# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 5: Examining the Alert Structure and Creating the Storage Table
# Section: 5.2 Checking Which Fields Are Safe to Store
# Run on: security-core VM 220 (root)
# Script 2 of chapter 5 in this part

python3 - <<'PY'
import json
from pathlib import Path
from collections import Counter

p = Path("/var/ossec/logs/alerts/alerts.json")
data_keys = Counter()
rule_groups = Counter()
mitre_keys = Counter()
count = 0

with p.open(errors="replace") as f:
    for line in f:
        try:
            obj = json.loads(line)
        except json.JSONDecodeError:
            continue

        count += 1
        data = obj.get("data")
        if isinstance(data, dict):
            data_keys.update(data.keys())

        rule = obj.get("rule")
        if isinstance(rule, dict):
            groups = rule.get("groups", [])
            if isinstance(groups, list):
                rule_groups.update(str(x) for x in groups)

            mitre = rule.get("mitre")
            if isinstance(mitre, dict):
                mitre_keys.update(mitre.keys())

print("TOTAL_VALID_ALERTS:", count)
print("\nDATA FIELD NAMES (TOP 40):")
for key, n in data_keys.most_common(40):
    print(f"{key}: {n}")

print("\nRULE GROUPS (TOP 30):")
for key, n in rule_groups.most_common(30):
    print(f"{key}: {n}")

print("\nMITRE FIELD NAMES:")
for key, n in mitre_keys.most_common():
    print(f"{key}: {n}")
PY
