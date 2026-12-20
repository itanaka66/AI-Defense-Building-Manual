# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 11: Activating the Fixes (Restart)
# Section: 11.3 Checks After the Restart
# Run on: security-core VM 220 (root)
# Script 3 of chapter 11 in this part

echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== RECENT LOGS ==="
journalctl -u wazuh-collector -n 20 --no-pager

echo
echo "=== PRODUCTION CODE HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== STATE AND ALERT FILE ==="
python3 - <<'PY'
import json
from pathlib import Path

state_path = Path("/var/lib/wazuh-collector/state.json")
alerts_path = Path("/var/ossec/logs/alerts/alerts.json")

state = json.loads(state_path.read_text())
st = alerts_path.stat()

print("state:", state)
print("file_inode:", st.st_ino)
print("file_size:", st.st_size)
print("inode_match:", state["inode"] == st.st_ino)
print("offset_within_file:", 0 <= state["offset"] <= st.st_size)
print("state_owner:", state_path.stat().st_uid, state_path.stat().st_gid)
print("state_mode:", oct(state_path.stat().st_mode & 0o777))
PY
