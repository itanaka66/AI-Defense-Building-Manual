echo "=== SERVICE ==="
systemctl is-active wazuh-collector.service

echo
echo "=== RESTART COUNT ==="
systemctl show wazuh-collector.service -p NRestarts

echo
echo "=== PRODUCTION SCRIPT HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py
