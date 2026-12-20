# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 3: Deciding the Fields to Pass to the LLM
# Section: 3.3 Constraints of the Seven Fields
# Run on: VM 220
# Script 3 of chapter 3 in this part

echo "===== LLM SAFE-FIELD CONSTRAINT VALIDATION ====="

python3 - <<'PY'
import json
import re
from datetime import datetime
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

stats = Counter()
max_lengths = Counter()
max_groups = 0
bad_examples = Counter()

def check_string(value, pattern=None, max_length=None):
    if not isinstance(value, str):
        return False
    if max_length is not None and len(value) > max_length:
        return False
    if any(ord(c) < 32 or ord(c) == 127 for c in value):
        return False
    if pattern and not re.fullmatch(pattern, value):
        return False
    return True

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        obj = json.loads(line)
        rule = obj.get("rule") or {}
        decoder = obj.get("decoder") or {}
        agent = obj.get("agent") or {}

        ts = obj.get("timestamp")
        rid = rule.get("id")
        level = rule.get("level")
        groups = rule.get("groups")
        desc = rule.get("description")
        dec = decoder.get("name")
        aid = agent.get("id")

        checks = {
            "timestamp": False,
            "rule.id": check_string(rid, r"[0-9]{1,16}", 16),
            "rule.level": isinstance(level, int) and not isinstance(level, bool) and 0 <= level <= 16,
            "rule.groups": isinstance(groups, list) and all(
                check_string(x, r"[A-Za-z0-9_.-]{1,64}", 64)
                for x in groups
            ),
            "rule.description": check_string(desc, max_length=160),
            "decoder.name": check_string(dec, r"[A-Za-z0-9_.-]{1,64}", 64),
            "agent.id": check_string(aid, r"[0-9]{1,16}", 16),
        }

        if isinstance(ts, str):
            try:
                datetime.fromisoformat(ts.replace("Z", "+00:00"))
                checks["timestamp"] = True
            except ValueError:
                pass

        for name, valid in checks.items():
            stats[name + (".valid" if valid else ".invalid")] += 1

        for name, value in (
            ("rule.id", rid),
            ("rule.description", desc),
            ("decoder.name", dec),
            ("agent.id", aid),
        ):
            if isinstance(value, str):
                max_lengths[name] = max(max_lengths[name], len(value))

        if isinstance(groups, list):
            max_groups = max(max_groups, len(groups))

print("FIELD_VALIDATION_COUNTS:")
for name in (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
):
    print(
        f"{name}: "
        f"valid={stats[name + '.valid']} "
        f"invalid={stats[name + '.invalid']}"
    )

print("\nMAX_STRING_LENGTHS:")
for name, length in sorted(max_lengths.items()):
    print(f"{name}: {length}")

print(f"\nMAX_GROUPS_PER_EVENT={max_groups}")
print("FIELD_VALUES_DISPLAYED=NO")
print("EVENT_CONTENT_DISPLAYED=NO")
PY
