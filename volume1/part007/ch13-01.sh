# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 13: Failed Saves at Rotation and Final Checks
# Section: 13.1 The Production Running State (Reads Only)
# Run on: security-core VM 220 (root)
# Script 1 of chapter 13 in this part

echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "=== PRODUCTION CODE HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== STATE AND ALERT FILE ==="
python3 - <<'PY'
import json
import os
from pathlib import Path

state_path = Path("/var/lib/wazuh-collector/state.json")
alert_path = Path("/var/ossec/logs/alerts/alerts.json")

state = json.loads(state_path.read_text())
state_stat = state_path.stat()
alert_stat = alert_path.stat()

print("state_owner_uid:", state_stat.st_uid)
print("state_owner_gid:", state_stat.st_gid)
print("state_mode:", oct(state_stat.st_mode & 0o777))
print("state_inode:", state["inode"])
print("state_offset:", state["offset"])
print("alert_inode:", alert_stat.st_ino)
print("alert_size:", alert_stat.st_size)
print("inode_match:", state["inode"] == alert_stat.st_ino)
print("offset_within_file:", 0 <= state["offset"] <= alert_stat.st_size)
print("state_at_eof:", state["offset"] == alert_stat.st_size)
PY
