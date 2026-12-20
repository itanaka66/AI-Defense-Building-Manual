# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 3: Looking for Events That Were Not Saved
# Section: 3.3 The Cause
# Run on: VM 220
# Script 6 of chapter 3 in this part

python3 - <<'PY'
import gzip
import json
from pathlib import Path
from datetime import datetime, timezone

path = Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz")
cutoff = datetime(2026, 11, 18, 11, 0, 48, tzinfo=timezone.utc)

before = 0
after = 0
invalid = 0

with gzip.open(path, "rt", encoding="utf-8") as f:
    for line in f:
        try:
            obj = json.loads(line)
            ts = datetime.fromisoformat(obj["timestamp"].replace("Z", "+00:00"))
            if ts < cutoff:
                before += 1
            else:
                after += 1
        except (ValueError, KeyError, TypeError, json.JSONDecodeError):
            invalid += 1

print("BEFORE_COLLECTOR_START:", before)
print("AT_OR_AFTER_COLLECTOR_START:", after)
print("INVALID_RECORDS:", invalid)
print("ARCHIVE_TOTAL:", before + after + invalid)
PY
