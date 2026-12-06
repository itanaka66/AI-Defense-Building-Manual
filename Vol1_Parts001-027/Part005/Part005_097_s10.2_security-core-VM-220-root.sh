set -e

echo "=== PYTHON SYNTAX ==="
python3 -m py_compile \
  /usr/local/lib/wazuh-collector/collector.py

echo "PASS: Python syntax"

echo
echo "=== PRODUCTION HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== SERVICE STATUS ==="
systemctl is-active wazuh-collector.service || true
systemctl show wazuh-collector.service \
  -p User -p Group -p ExecStart -p Restart -p RestartSec

echo
echo "=== STATE FILE PERMISSIONS ==="
stat -c '%n | %U:%G | %a | %s bytes' \
  /var/lib/wazuh-collector/state.json
