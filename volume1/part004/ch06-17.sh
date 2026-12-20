# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.5 Checking the Test Version and the Production State
# Run on: security-core VM 220 (root)
# Script 17 of chapter 6 in this part

python3 - <<'PY'
import json
from pathlib import Path

state_path = Path("/var/lib/wazuh-collector/state.json")
alert_path = Path("/var/ossec/logs/alerts/alerts.json")

state = json.loads(state_path.read_text(encoding="utf-8"))
alert_stat = alert_path.stat()

inode_ok = state.get("inode") == alert_stat.st_ino
offset_ok = state.get("offset") == alert_stat.st_size

print("STATE JSON: PASS")
print("INODE MATCH:", "PASS" if inode_ok else "FAIL")
print("OFFSET MATCH:", "PASS" if offset_ok else "FAIL")

if not inode_ok or not offset_ok:
    raise SystemExit("STATE CONSISTENCY CHECK FAILED")
PY
