echo "===== SERVICE STATUS ====="
systemctl status wazuh-collector.service --no-pager -l

echo
echo "===== ENABLED STATUS ====="
systemctl is-enabled wazuh-collector.service

echo
echo "===== RESTART COUNT ====="
systemctl show wazuh-collector.service -p NRestarts
