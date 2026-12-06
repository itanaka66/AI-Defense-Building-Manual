sudo bash -c '
echo "=== ALERT DIRECTORY PERMISSIONS ==="
namei -l /var/ossec/logs/alerts
getfacl -p /var/ossec/logs/alerts
echo
echo "=== ALERT FILE PERMISSIONS ==="
stat -c "%n | %U:%G | %a | %s bytes" /var/ossec/logs/alerts/alerts.json
getfacl -p /var/ossec/logs/alerts/alerts.json
echo
echo "=== INODE SEARCH FUNCTION ==="
sed -n "290,375p" /usr/local/lib/wazuh-collector/collector.py
echo
echo "=== SYSTEMD ACCESS RULES ==="
systemctl cat wazuh-collector
'
