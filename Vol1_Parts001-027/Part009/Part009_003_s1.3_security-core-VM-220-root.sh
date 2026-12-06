setfacl -m u:wazuh-collector:r-- \
  /var/ossec/logs/alerts/alerts.json

echo "=== UPDATED FILE ACL ==="
getfacl -p /var/ossec/logs/alerts/alerts.json

echo
echo "=== READ TEST ==="
runuser -u wazuh-collector -- \
  test -r /var/ossec/logs/alerts/alerts.json
echo "read_test_exit_code=$?"
