echo "=== PRODUCTION COLLECTOR SHA256 ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== PRODUCTION SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== RESTART COUNT ==="
systemctl show wazuh-collector.service -p NRestarts --value
