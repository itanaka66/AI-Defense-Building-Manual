# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 2: Reconciling Wazuh and the DB Event by Event
# Section: 2.1 The Collector's Running State and Read Position
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

python3 - <<'PY'
import json
import os

state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"

with open(state_path, "r") as f:
    state = json.load(f)

st = os.stat(alert_path)

saved_inode = state.get("inode")
saved_offset = state.get("offset")

print("=== COLLECTOR STATE ===")
print("saved_inode:", saved_inode)
print("saved_offset:", saved_offset)

print("\n=== CURRENT ALERT FILE ===")
print("current_inode:", st.st_ino)
print("current_size:", st.st_size)

print("\n=== COMPARISON ===")
if saved_inode == st.st_ino:
    unread = st.st_size - saved_offset
    print("inode_match: PASS")
    print("unread_bytes:", unread)
    print("offset_within_file:", 0 <= saved_offset <= st.st_size)
else:
    print("inode_match: FAIL")
    print("Rotation or file replacement requires investigation.")
PY
