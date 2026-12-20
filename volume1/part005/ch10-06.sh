# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.3 Stability After Startup and Keeping Up with Reading
# Run on: security-core VM 220 (root)
# Script 6 of chapter 10 in this part

sleep 30

echo "=== SERVICE HEALTH ==="
systemctl show wazuh-collector.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "=== READ POSITION ==="
sudo -u wazuh-collector /usr/bin/python3 - <<'PY'
import json
import os

state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"

with open(state_path, "r", encoding="utf-8") as f:
    state = json.load(f)

st = os.stat(alert_path)

print("saved_inode:", state["inode"])
print("current_inode:", st.st_ino)
print("saved_offset:", state["offset"])
print("current_file_size:", st.st_size)

if state["inode"] == st.st_ino:
    print("unread_bytes:", max(0, st.st_size - state["offset"]))
else:
    print("NOTICE: rotation detected")
PY

echo
echo "=== RECENT ERRORS ==="
journalctl -u wazuh-collector.service \
  --since "1 minute ago" \
  -p warning --no-pager
