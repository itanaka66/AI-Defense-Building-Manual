# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.5 Checks Before Deploying
# Run on: security-core VM 220 (root)
# Script 6 of chapter 9 in this part

echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "=== PRODUCTION HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== STATE METADATA ==="
stat -c 'owner=%U:%G mode=%a size=%s' \
  /var/lib/wazuh-collector/state.json

echo
echo "=== STATE / ALERT FILE CONSISTENCY ==="
python3 - <<'PY'
import json
from pathlib import Path

state_path = Path("/var/lib/wazuh-collector/state.json")
alert_path = Path("/var/ossec/logs/alerts/alerts.json")

state = json.loads(state_path.read_text())
st = alert_path.stat()

print("state_inode:", state["inode"])
print("file_inode:", st.st_ino)
print("state_offset:", state["offset"])
print("file_size:", st.st_size)
print("inode_match:", state["inode"] == st.st_ino)
print("offset_within_file:", 0 <= state["offset"] <= st.st_size)
PY
