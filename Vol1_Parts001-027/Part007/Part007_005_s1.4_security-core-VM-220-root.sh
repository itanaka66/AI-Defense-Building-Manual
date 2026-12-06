echo "=== JOURNAL SINCE RESTART ==="
journalctl -u wazuh-collector \
  --since "2026-11-18 21:53:00" \
  --no-pager

echo
echo "=== STATE FILE METADATA ==="
stat -c '%n | %U:%G | %a | %s bytes | modified=%y' \
  /var/lib/wazuh-collector/state.json

echo
echo "=== STATE VALUES ==="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/lib/wazuh-collector/state.json")
s = json.loads(p.read_text())
print("inode:", s["inode"])
print("offset:", s["offset"])
PY

echo
echo "=== SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
