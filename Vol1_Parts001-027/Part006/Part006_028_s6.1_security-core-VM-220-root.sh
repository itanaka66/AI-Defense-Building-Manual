echo "=== ALERT DIRECTORY ACL ==="
getfacl -p \
  /var/ossec/logs/alerts \
  /var/ossec/logs/alerts/2026 \
  /var/ossec/logs/alerts/2026/Nov

echo
echo "=== CURRENT JSON FILE ACL ==="
getfacl -p \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json

echo
echo "=== PRODUCTION HASH ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py
