systemctl start wazuh-collector.service

sleep 3

echo "=== SERVICE STATUS ==="
systemctl is-active wazuh-collector.service

echo
echo "=== SERVICE DETAILS ==="
systemctl show wazuh-collector.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p ExecMainStatus

echo
echo "=== RECENT JOURNAL ==="
journalctl -u wazuh-collector.service -n 20 --no-pager
