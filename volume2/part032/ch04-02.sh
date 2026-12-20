# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 4: Preparing the Recovery
# Section: 4.2 IDs Inside the Archives
# Run on: VM 220
# Script 2 of chapter 4 in this part

python3 - <<'PY'
import gzip
import json
from pathlib import Path
from collections import Counter

base = Path("/var/ossec/logs/alerts/2026/Nov")
files = [
    base / "ossec-alerts-17.json.gz",
    base / "ossec-alerts-18.json.gz",
]

ids = Counter()
invalid = 0
total = 0

for path in files:
    file_count = 0
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            total += 1
            file_count += 1
            try:
                obj = json.loads(line)
                event_id = obj.get("id")
                if isinstance(event_id, str) and event_id:
                    ids[event_id] += 1
                else:
                    invalid += 1
            except (json.JSONDecodeError, UnicodeDecodeError):
                invalid += 1

    print(f"{path.name}: records={file_count}")

duplicates = sum(count - 1 for count in ids.values() if count > 1)

print("TOTAL_RECORDS:", total)
print("VALID_EVENT_IDS:", sum(ids.values()))
print("UNIQUE_EVENT_IDS:", len(ids))
print("DUPLICATE_ID_OCCURRENCES:", duplicates)
print("INVALID_OR_MISSING_IDS:", invalid)
PY
