echo "===== COLLECTOR SERVICE ====="
systemctl show wazuh-collector.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p MemoryCurrent \
  -p CPUUsageNSec

echo
echo "===== RECENT COLLECTOR LOG ====="
journalctl -u wazuh-collector.service \
  -n 15 --no-pager -o cat
