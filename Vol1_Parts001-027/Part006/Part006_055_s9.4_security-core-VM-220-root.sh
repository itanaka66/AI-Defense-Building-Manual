echo "=== DEFAULT ACL ON ALERT ROOT ==="
getfacl -cp /var/ossec/logs/alerts \
  | grep '^default:'

echo
echo "=== EXISTING JSON FILE ACL ==="
getfacl -cp /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json

echo
echo "=== COLLECTOR READ ACCESS TO CURRENT JSON ==="
sudo -u wazuh-collector test -r \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json \
  && echo "PASS: JSON readable" \
  || echo "FAIL: JSON unreadable"
