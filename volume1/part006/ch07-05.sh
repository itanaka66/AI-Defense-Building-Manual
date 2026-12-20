# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 7: Deploying the Recursive-Search Version to Production
# Section: 7.3 Restarting and Checking
# Run on: security-core VM 220 (root)
# Script 5 of chapter 7 in this part

echo "=== LOGS SINCE NEW START ==="
journalctl -u wazuh-collector \
  --since "2026-11-18 20:54:31" \
  --no-pager

echo
echo "=== PROCESS STATUS ==="
ps -p 90884 -o pid,ppid,stat,etime,%cpu,%mem,cmd

echo
echo "=== COLLECTOR STATE ==="
/usr/bin/python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/lib/wazuh-collector/state.json")
s = json.loads(p.read_text())
print("saved_inode =", s.get("inode"))
print("saved_offset =", s.get("offset"))
PY

echo
echo "=== CURRENT ALERT FILE ==="
stat -c 'inode=%i size=%s' /var/ossec/logs/alerts/alerts.json

echo
echo "=== PRODUCTION HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py
