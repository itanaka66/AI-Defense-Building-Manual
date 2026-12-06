echo "=== PYTHON VERSION ==="
python3 --version

echo
echo "=== COLLECTOR IMPORTS AND CONFIGURATION ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '1,120p'

echo
echo "=== SYSTEMD VERSION ==="
systemd --version | head -n 2

echo
echo "=== PRODUCTION SERVICE STATUS ==="
systemctl show wazuh-collector \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts
