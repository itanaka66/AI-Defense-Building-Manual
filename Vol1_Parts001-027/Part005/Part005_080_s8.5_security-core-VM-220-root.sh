systemctl restart wazuh-collector &&
sleep 2 &&
echo "=== SERVICE ===" &&
systemctl is-active wazuh-collector &&
systemctl show wazuh-collector \
  -p MainPID \
  -p NRestarts \
  -p ActiveEnterTimestamp &&
echo "=== JOURNAL ===" &&
journalctl -u wazuh-collector -n 30 --no-pager
