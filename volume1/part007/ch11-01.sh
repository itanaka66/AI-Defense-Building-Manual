# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 11: Activating the Fixes (Restart)
# Section: 11.1 Checking the Diff and Running State
# Run on: security-core VM 220 (root)
# Script 1 of chapter 11 in this part

echo "=== PRODUCTION DIFF ==="
diff -u \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-step330-29g-20261119 \
  /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== SYNTAX ==="
python3 -m py_compile /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== PRODUCTION HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== STATE INTEGRITY ==="
python3 - <<'PY'
import json
from pathlib import Path

state_path = Path("/var/lib/wazuh-collector/state.json")
alerts_path = Path("/var/ossec/logs/alerts/alerts.json")

state = json.loads(state_path.read_text())
st = alerts_path.stat()

print("state_owner:", state_path.stat().st_uid, state_path.stat().st_gid)
print("state_mode:", oct(state_path.stat().st_mode & 0o777))
print("state_inode:", state["inode"])
print("file_inode:", st.st_ino)
print("state_offset:", state["offset"])
print("file_size:", st.st_size)
print("inode_match:", state["inode"] == st.st_ino)
print("offset_within_file:", 0 <= state["offset"] <= st.st_size)
PY
