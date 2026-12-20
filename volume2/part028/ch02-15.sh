# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 2: The Collector Had Stopped
# Section: 2.5 The Search and the Saved Position
# Run on: security-core VM 220 (root)
# Script 15 of chapter 2 in this part

python3 - <<'PY'
import json, os
from pathlib import Path

state_path = Path("/var/lib/wazuh-collector/state.json")
alert_path = Path("/var/ossec/logs/alerts/alerts.json")

try:
    state = json.loads(state_path.read_text())
    print("STATE_INODE:", state.get("inode"))
    print("STATE_OFFSET:", state.get("offset"))
except Exception as e:
    print("STATE_READ_ERROR:", type(e).__name__)

try:
    st = alert_path.stat()
    print("CURRENT_INODE:", st.st_ino)
    print("CURRENT_SIZE:", st.st_size)
except Exception as e:
    print("CURRENT_FILE_ERROR:", type(e).__name__)
PY
