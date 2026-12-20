# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 1: Tallying the Alerts
# Section: 1.2 Rules and Classification Groups
# Run on: VM 220
# Script 2 of chapter 1 in this part

echo "===== WAZUH RULE CLASSIFICATION SUMMARY ====="

python3 - <<'PY'
import json
from collections import Counter
from datetime import datetime, timezone

path = "/var/ossec/logs/alerts/alerts.json"

rule_ids = Counter()
groups = Counter()
levels = Counter()
timestamps = []

total = 0
invalid = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            obj = json.loads(line)
            rule = obj.get("rule") or {}

            level = rule.get("level")
            if not isinstance(level, int):
                invalid += 1
                continue

            total += 1
            levels[level] += 1

            rid = rule.get("id")
            if rid is not None:
                rule_ids[str(rid)] += 1

            rule_groups = rule.get("groups", [])
            if isinstance(rule_groups, list):
                for group in rule_groups:
                    if isinstance(group, str):
                        groups[group] += 1

            ts = obj.get("timestamp")
            if isinstance(ts, str):
                try:
                    timestamps.append(
                        datetime.fromisoformat(ts.replace("Z", "+00:00"))
                    )
                except ValueError:
                    pass

        except Exception:
            invalid += 1

print(f"VALID_ALERTS={total}")
print(f"INVALID_RECORDS={invalid}")

print("LEVEL_DISTRIBUTION:")
for key, value in sorted(levels.items()):
    print(f"  LEVEL_{key}={value}")

print("TOP_RULE_IDS:")
for key, value in rule_ids.most_common(15):
    print(f"  RULE_ID={key} COUNT={value}")

print("TOP_RULE_GROUPS:")
for key, value in groups.most_common(15):
    print(f"  GROUP={key} COUNT={value}")

if timestamps:
    print("OLDEST_TIMESTAMP=" + min(timestamps).isoformat())
    print("NEWEST_TIMESTAMP=" + max(timestamps).isoformat())

print("EVENT_BODY_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
