# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 8: Auditing Ingestion After the Restart
# Section: 8.5 Keeping Up with Reading and the Count After the Restart
# Run on: security-core VM 220 (root)
# Script 5 of chapter 8 in this part

echo "=== WAZUH ALERT FILE ==="
stat -c 'inode=%i size=%s modified=%y' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "=== COLLECTOR STATE ==="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/lib/wazuh-collector/state.json")
s = json.loads(p.read_text())
print("inode =", s.get("inode"))
print("offset =", s.get("offset"))
PY

echo
echo "=== COLLECTOR STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
