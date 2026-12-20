# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 2: The Second Cause: The Saved inode Had Disappeared
# Section: 2.3 Listing the Log Files
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

echo "=== ALERT LOG FILE INVENTORY ==="
find /var/ossec/logs/alerts -xdev -type f \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS inode=%i size=%s owner=%u:%g mode=%m %p\n' \
  | sort

echo
echo "=== LOG ROTATION CONFIGURATION ==="
grep -RInE 'alerts\.json|ossec-alerts|rotate|compress|daily|weekly' \
  /etc/logrotate.conf /etc/logrotate.d 2>/dev/null

echo
echo "=== CURRENT ALERT FILE TIMESTAMPS ==="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/ossec/logs/alerts/alerts.json")
count = 0
first = None
last = None
invalid = 0

with p.open("r", encoding="utf-8") as f:
    for line in f:
        try:
            obj = json.loads(line)
            ts = obj.get("timestamp")
            if ts is not None:
                first = first or ts
                last = ts
            count += 1
        except Exception:
            invalid += 1

print(f"valid_json_lines={count}")
print(f"invalid_lines={invalid}")
print(f"first_timestamp={first}")
print(f"last_timestamp={last}")
PY
