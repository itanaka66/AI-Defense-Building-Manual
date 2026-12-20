# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 4: Recording the State Before the Switch
# Section: 4.2 The Collector's Read Position
# Run on: VM 220
# Script 2 of chapter 4 in this part

python3 - <<'PY'
import json, os
state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"
with open(state_path) as f:
    state = json.load(f)
st = os.stat(alert_path)
print("STATE_INODE:", state.get("inode"))
print("STATE_OFFSET:", state.get("offset"))
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("INODE_MATCH:", state.get("inode") == st.st_ino)
print("OFFSET_AT_EOF:", state.get("offset") == st.st_size)
print("UNPROCESSED_BYTES:", max(0, st.st_size - state.get("offset", 0)) if state.get("inode") == st.st_ino else "inode mismatch")
PY
