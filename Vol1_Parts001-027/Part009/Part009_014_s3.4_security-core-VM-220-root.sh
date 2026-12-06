setfacl -m u:wazuh-collector:r-- \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz

echo "=== VERIFY ACL ==="
getfacl -p \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz

echo
echo "=== VERIFY COLLECTOR ACCESS ==="
if runuser -u wazuh-collector -- test -r \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz; then
  echo "archive_readable=YES"
else
  echo "archive_readable=NO"
fi
