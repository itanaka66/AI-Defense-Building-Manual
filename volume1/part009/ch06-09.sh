# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 6: Checking the Events in the DB
# Section: 6.4 Measuring the Ingestion Delay
# Run on: security-core VM 220 (root)
# Script 9 of chapter 6 in this part

echo "=== COLLECTOR STATE ==="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/lib/wazuh-collector/state.json")
state = json.loads(p.read_text())
print("state_inode:", state.get("inode"))
print("state_offset:", state.get("offset"))
PY

echo
echo "=== ACTIVE ALERT FILE ==="
stat -c 'inode=%i size=%s mtime=%y' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "=== COLLECTOR STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
