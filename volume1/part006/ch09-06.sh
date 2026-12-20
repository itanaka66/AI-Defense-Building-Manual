# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 9: How Rotation Works and the Restart History
# Section: 9.3 History of the Collector's Stops
# Run on: security-core VM 220 (root)
# Script 6 of chapter 9 in this part

echo "=== COLLECTOR JOURNAL ==="
journalctl -u wazuh-collector \
  --since "2026-11-18 00:00:00" \
  --no-pager \
  | grep -E 'starting|Resuming|rotation|PostgreSQL|ERROR|WARNING|Stopping|Started'

echo
echo "=== COLLECTOR CURRENT STATE ==="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/lib/wazuh-collector/state.json")
s = json.loads(p.read_text())
print("inode:", s.get("inode"))
print("offset:", s.get("offset"))
PY

echo
echo "=== CURRENT ALERT FILE ==="
stat -c 'inode=%i size=%s modified=%y' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "=== COLLECTOR PROCESS ==="
systemctl show wazuh-collector \
  -p MainPID -p NRestarts -p ActiveState -p SubState
