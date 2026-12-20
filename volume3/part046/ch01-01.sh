# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 1: Tallying the Alerts
# Section: 1.1 Count and Severity
# Run on: VM 220
# Script 1 of chapter 1 in this part

echo "===== WAZUH ALERT AGGREGATION (SANITIZED) ====="

python3 - <<'PY'
import json
import os
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

counts = Counter()
total = 0
malformed = 0

if not os.path.isfile(path):
    print("ALERT_FILE=NOT_FOUND")
else:
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            if not line.strip():
                continue
            try:
                obj = json.loads(line)
                level = obj.get("rule", {}).get("level")
                if isinstance(level, int):
                    counts[level] += 1
                    total += 1
                else:
                    malformed += 1
            except Exception:
                malformed += 1

    print(f"ALERT_RECORDS_WITH_LEVEL={total}")
    print(f"RECORDS_WITHOUT_VALID_LEVEL={malformed}")
    print("LEVEL_COUNTS:")
    for level in sorted(counts):
        print(f"  LEVEL_{level}={counts[level]}")

print()
print("RAW_EVENT_CONTENT=NOT_DISPLAYED")
PY

echo
echo "===== LOGCOLLECTOR PID CHECK ====="
ps -p 1876 -o pid,ppid,stat,comm,args

echo
echo "===== ALERT FILE METADATA ====="
stat -c 'SIZE=%s MTIME=%y OWNER=%U:%G MODE=%a' \
  /var/ossec/logs/alerts/alerts.json
