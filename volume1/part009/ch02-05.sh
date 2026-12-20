# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 2: The Second Cause: The Saved inode Had Disappeared
# Section: 2.5 Checking the Boundary Between the 19th and Today
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

python3 - <<'PY'
import gzip
import json
from pathlib import Path

files = [
    (Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz"), True),
    (Path("/var/ossec/logs/alerts/alerts.json"), False),
]

for path, compressed in files:
    opener = gzip.open if compressed else open
    count = 0
    invalid = 0
    first = None
    last = None
    missing_id = 0
    missing_ts = 0

    with opener(path, "rb") as stream:
        for line in stream:
            if not line.strip():
                continue
            try:
                event = json.loads(line)
                event_id = event.get("id")
                timestamp = event.get("timestamp")

                if not isinstance(event_id, str) or not event_id:
                    missing_id += 1
                if not isinstance(timestamp, str):
                    missing_ts += 1
                    continue

                first = first or timestamp
                last = timestamp
                count += 1
            except Exception:
                invalid += 1

    print(f"FILE={path.name}")
    print(f"  events_with_timestamp={count}")
    print(f"  invalid_json={invalid}")
    print(f"  missing_event_id={missing_id}")
    print(f"  missing_timestamp={missing_ts}")
    print(f"  first_timestamp={first}")
    print(f"  last_timestamp={last}")
PY
