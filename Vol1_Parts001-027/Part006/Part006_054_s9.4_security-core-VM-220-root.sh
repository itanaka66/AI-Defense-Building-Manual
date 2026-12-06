echo "=== ALERT DIRECTORY ACL ==="
getfacl -p /var/ossec/logs/alerts

echo
echo "=== YEAR DIRECTORY ACL ==="
getfacl -p /var/ossec/logs/alerts/2026

echo
echo "=== MONTH DIRECTORY ACL ==="
getfacl -p /var/ossec/logs/alerts/2026/Nov

echo
echo "=== COLLECTOR USER ACCESS ==="
sudo -u wazuh-collector test -r /var/ossec/logs/alerts \
  && echo "PASS: directory readable" \
  || echo "FAIL: directory unreadable"

sudo -u wazuh-collector test -x /var/ossec/logs/alerts \
  && echo "PASS: directory searchable" \
  || echo "FAIL: directory not searchable"
