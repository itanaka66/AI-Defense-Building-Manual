echo "===== COLLECTOR ACCOUNT ====="
id wazuh-collector

echo
echo "===== DIRECTORY ACL ====="
getfacl -p /var/ossec
getfacl -p /var/ossec/logs
getfacl -p /var/ossec/logs/alerts

echo
echo "===== PATH ACCESS ====="
namei -l /var/ossec/logs/alerts/alerts.json
