echo "===== ALERT FILE ACL ====="
getfacl -p /var/ossec/logs/alerts/alerts.json

echo
echo "===== PARENT DIRECTORY ACL ====="
getfacl -p /var/ossec/logs

echo
echo "===== ALERT DIRECTORY ACL ====="
getfacl -p /var/ossec/logs/alerts
