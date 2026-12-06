echo "=== SERVICE RUNTIME ==="
systemctl show wazuh-collector.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p ActiveEnterTimestamp \
  -p ExecMainStartTimestamp

echo
echo "=== PROCESS ==="
ps -p "$(systemctl show -p MainPID --value wazuh-collector.service)" \
  -o pid,etime,%cpu,%mem,stat,cmd

echo
echo "=== LATEST COLLECTOR LOGS ==="
journalctl -u wazuh-collector.service -n 15 --no-pager
