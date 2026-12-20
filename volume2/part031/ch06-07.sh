# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 6: Checks Before Waiting for the Switch
# Section: 6.3 The Baseline Just Before the Switch
# Run on: VM 220
# Script 7 of chapter 6 in this part

python3 - <<'PY'
import json, os
p = "/var/ossec/logs/alerts/alerts.json"
s = "/var/lib/wazuh-collector/state.json"
st = os.stat(p)
with open(s) as f:
    state = json.load(f)
print("CURRENT_INODE:", st.st_ino)
print("CURRENT_SIZE:", st.st_size)
print("STATE_INODE:", state.get("inode"))
print("STATE_OFFSET:", state.get("offset"))
print("INODE_MATCH:", state.get("inode") == st.st_ino)
print("OFFSET_AT_EOF:", state.get("offset") == st.st_size)
print("UNPROCESSED_BYTES:", st.st_size - state.get("offset", 0) if state.get("inode") == st.st_ino else "inode mismatch")
PY
