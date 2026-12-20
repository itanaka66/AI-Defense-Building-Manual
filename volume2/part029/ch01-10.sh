# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 29 — Chapter 1: Looking for the Previous File
# Section: 1.4 The Current File
# Run on: VM 220
# Script 10 of chapter 1 in this part

python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/ossec/logs/alerts/alerts.json")
size = 0
lines = 0
invalid = 0
last_byte = None

with p.open("rb") as f:
    while True:
        line = f.readline()
        if not line:
            break
        size += len(line)
        lines += 1
        last_byte = line[-1:]
        try:
            json.loads(line)
        except Exception:
            invalid += 1

print("CURRENT_INODE:", p.stat().st_ino)
print("CURRENT_BYTES:", size)
print("LINE_COUNT:", lines)
print("INVALID_JSON_LINES:", invalid)
print("ENDS_WITH_NEWLINE:", last_byte == b"\n")
PY
