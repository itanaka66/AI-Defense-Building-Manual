# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 8: Auditing Ingestion After the Restart
# Section: 8.1 When the DB Connection Is Made
# Run on: security-core VM 220 (root)
# Script 1 of chapter 8 in this part

echo "=== COLLECTOR STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p ExecMainStatus

echo
echo "=== STATE ==="
python3 - <<'PY'
import json
from pathlib import Path

s = json.loads(
    Path("/var/lib/wazuh-collector/state.json").read_text()
)
print("inode =", s.get("inode"))
print("offset =", s.get("offset"))
PY

echo
echo "=== ALERT FILE ==="
stat -c 'inode=%i size=%s' /var/ossec/logs/alerts/alerts.json

echo
echo "=== RECENT APPLICATION LOGS ==="
journalctl -u wazuh-collector -n 12 --no-pager
