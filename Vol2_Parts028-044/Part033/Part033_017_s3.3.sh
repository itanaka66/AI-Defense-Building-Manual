echo "===== METRICS SERVICE ====="
systemctl status wazuh-collector-metrics.service --no-pager -l
echo "===== TIMER PROPERTIES ====="
systemctl show wazuh-collector-metrics.timer \
  -p ActiveState -p SubState -p LastTriggerUSec \
  -p NextElapseUSecRealtime -p NextElapseUSecMonotonic
echo "===== RECENT JOURNAL ====="
journalctl -u wazuh-collector-metrics.service -n 20 --no-pager
