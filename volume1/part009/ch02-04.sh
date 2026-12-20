# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 2: The Second Cause: The Saved inode Had Disappeared
# Section: 2.4 Matching the Compressed Files Against the Saved Position
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

python3 - <<'PY'
import gzip
import json
from pathlib import Path

base = Path("/var/ossec/logs/alerts/2026/Nov")
target_offset = 2774739

for day in ("17", "18", "19"):
    path = base / f"ossec-alerts-{day}.json.gz"
    if not path.exists():
        continue

    total = 0
    lines = 0
    first = None
    last = None
    before = None
    after = None
    boundary = None

    with gzip.open(path, "rb") as f:
        while True:
            start = total
            line = f.readline()
            if not line:
                break

            total += len(line)
            lines += 1

            try:
                obj = json.loads(line)
                ts = obj.get("timestamp")
            except Exception:
                ts = None

            if first is None:
                first = ts
            last = ts

            if start <= target_offset < total:
                boundary = (start, total)
                before = ts
            elif total <= target_offset:
                before = ts
            elif after is None and start >= target_offset:
                after = ts

    print(f"FILE={path.name}")
    print(f"  uncompressed_bytes={total}")
    print(f"  lines={lines}")
    print(f"  first_timestamp={first}")
    print(f"  last_timestamp={last}")
    print(f"  saved_offset={target_offset}")
    print(f"  offset_within_file={target_offset <= total}")
    print(f"  boundary_line_byte_range={boundary}")
    print(f"  timestamp_at_or_before_offset={before}")
    print(f"  timestamp_after_offset={after}")
PY
