# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 3: Looking for Events That Were Not Saved
# Section: 3.1 Time Ranges of the Archives
# Run on: VM 220
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import gzip
import json
from pathlib import Path

base = Path("/var/ossec/logs/alerts/2026/Nov")

for path in sorted(base.glob("ossec-alerts-*.json.gz")):
    count = 0
    first = None
    last = None
    missing_timestamp = 0

    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            try:
                obj = json.loads(line)
            except json.JSONDecodeError:
                continue

            ts = obj.get("timestamp")
            if not isinstance(ts, str):
                missing_timestamp += 1
                continue

            count += 1
            if first is None:
                first = ts
            last = ts

    print(
        f"{path.name}: events={count}, "
        f"first={first}, last={last}, "
        f"missing_timestamp={missing_timestamp}"
    )
PY
