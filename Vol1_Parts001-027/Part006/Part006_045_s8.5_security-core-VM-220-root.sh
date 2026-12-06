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
