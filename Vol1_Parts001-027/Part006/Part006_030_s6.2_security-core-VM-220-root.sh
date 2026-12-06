setfacl -m u:wazuh-collector:r-x \
  /var/ossec/logs/alerts

echo "=== UPDATED ACL ==="
getfacl -p /var/ossec/logs/alerts

echo
echo "=== ACCESS TEST ==="
sudo -u wazuh-collector test -r /var/ossec/logs/alerts &&
  echo "PASS: alerts directory readable"

sudo -u wazuh-collector test -x /var/ossec/logs/alerts &&
  echo "PASS: alerts directory searchable"
