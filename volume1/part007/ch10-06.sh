# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.4 Backup and Checks Before Deploying
# Run on: security-core VM 220 (root)
# Script 6 of chapter 10 in this part

cp -a /usr/local/lib/wazuh-collector/collector.py \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-step330-29g-20261119

echo "=== HASH ==="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  /usr/local/lib/wazuh-collector/collector.py.backup-before-step330-29g-20261119

echo
echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "=== STATE ==="
stat -c 'owner=%U:%G mode=%a size=%s' \
  /var/lib/wazuh-collector/state.json

python3 - <<'PY'
import json
from pathlib import Path

state = json.loads(
    Path("/var/lib/wazuh-collector/state.json").read_text()
)
st = Path("/var/ossec/logs/alerts/alerts.json").stat()

print("state_inode:", state["inode"])
print("file_inode:", st.st_ino)
print("state_offset:", state["offset"])
print("file_size:", st.st_size)
print("inode_match:", state["inode"] == st.st_ino)
print("offset_within_file:", 0 <= state["offset"] <= st.st_size)
PY
