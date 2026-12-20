# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 3: Deciding the Fields to Pass to the LLM
# Section: 3.2 Types and Missing Values of the Seven Fields
# Run on: VM 220
# Script 2 of chapter 3 in this part

echo "===== LLM SAFE-FIELD SCHEMA VALIDATION ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

fields = {
    "timestamp": lambda o: o.get("timestamp"),
    "rule.id": lambda o: (o.get("rule") or {}).get("id"),
    "rule.level": lambda o: (o.get("rule") or {}).get("level"),
    "rule.groups": lambda o: (o.get("rule") or {}).get("groups"),
    "rule.description": lambda o: (o.get("rule") or {}).get("description"),
    "decoder.name": lambda o: (o.get("decoder") or {}).get("name"),
    "agent.id": lambda o: (o.get("agent") or {}).get("id"),
}

stats = {
    name: {
        "types": Counter(),
        "missing": 0,
        "max_length": 0,
        "invalid": 0,
    }
    for name in fields
}

records = 0
bad_json = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            obj = json.loads(line)
            records += 1
        except Exception:
            bad_json += 1
            continue

        for name, getter in fields.items():
            value = getter(obj)
            item = stats[name]

            if value is None:
                item["missing"] += 1
                continue

            item["types"][type(value).__name__] += 1

            if isinstance(value, str):
                item["max_length"] = max(
                    item["max_length"], len(value)
                )
                if len(value) > 512:
                    item["invalid"] += 1
            elif isinstance(value, list):
                if not all(isinstance(x, str) for x in value):
                    item["invalid"] += 1
                else:
                    item["max_length"] = max(
                        item["max_length"],
                        max((len(x) for x in value), default=0)
                    )
            elif name == "rule.level":
                if not isinstance(value, int) or not 0 <= value <= 16:
                    item["invalid"] += 1
            elif name == "rule.id":
                if not isinstance(value, (str, int)):
                    item["invalid"] += 1

print(f"RECORDS={records}")
print(f"INVALID_JSON={bad_json}")

for name, item in stats.items():
    print(f"\nFIELD={name}")
    print(f"  TYPES={dict(item['types'])}")
    print(f"  MISSING={item['missing']}")
    print(f"  MAX_STRING_LENGTH={item['max_length']}")
    print(f"  INVALID_VALUES={item['invalid']}")

print("\nFIELD_VALUES_DISPLAYED=NO")
print("EVENT_CONTENT_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
