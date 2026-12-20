# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 4: Ingesting the 19th and Returning to Normal Collection
# Section: 4.2 Confirming the Return to Normal Collection
# Run on: security-core VM 220 (root)
# Script 2 of chapter 4 in this part

sleep 15

python3 - <<'PY'
import json
import os

state_path = "/var/lib/wazuh-collector/state.json"
alert_path = "/var/ossec/logs/alerts/alerts.json"

with open(state_path) as f:
    state = json.load(f)

st = os.stat(alert_path)

print(f"state_inode={state['inode']}")
print(f"alert_inode={st.st_ino}")
print(f"state_offset={state['offset']}")
print(f"alert_size={st.st_size}")
print(f"inode_match={state['inode'] == st.st_ino}")
print(f"at_or_near_eof={state['offset'] <= st.st_size}")
print(f"remaining_bytes={max(0, st.st_size - state['offset'])}")
PY

echo
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
