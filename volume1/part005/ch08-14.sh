# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.6 Stopping the Automatic Restarts
# Run on: security-core VM 220 (root)
# Script 14 of chapter 8 in this part

echo "=== ALERT FILES (NAME / INODE / SIZE) ==="
find /var/ossec/logs/alerts \
  -maxdepth 1 -type f \
  -printf '%f | inode=%i | size=%s bytes\n' |
  sort

echo
echo "=== COLLECTOR STATE ==="
stat -c '%U:%G | %a | %s bytes' \
  /var/lib/wazuh-collector/state.json

python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/lib/wazuh-collector/state.json")
state = json.loads(p.read_text())
print("state inode:", state.get("inode"))
print("state offset:", state.get("offset"))
PY

echo
echo "=== CURRENT ALERT FILE ==="
stat -c 'inode=%i | size=%s bytes' \
  /var/ossec/logs/alerts/alerts.json
