# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 11: Activating the Fixes (Restart)
# Section: 11.4 Ingestion and Keeping Up with the Read Position
# Run on: security-core VM 220 (root)
# Script 6 of chapter 11 in this part

echo "=== SERVICE ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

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
print("state_at_eof:", state["offset"] == st.st_size)
print("state_owner:", state_path.stat().st_uid, state_path.stat().st_gid)
print("state_mode:", oct(state_path.stat().st_mode & 0o777))
PY

echo
echo "=== POST-RESTART WARNINGS / ERRORS ==="
journalctl -u wazuh-collector --since "2026-11-18 23:04:00" --no-pager \
  | grep -Ei 'error|warning|traceback|failed|duplicate|invalid json|alert rejected' \
  || true

echo
echo "=== ACTIVE PROCESS ==="
ps -o pid,uid,gid,etimes,stat,cmd -p "$(systemctl show -p MainPID --value wazuh-collector)"
