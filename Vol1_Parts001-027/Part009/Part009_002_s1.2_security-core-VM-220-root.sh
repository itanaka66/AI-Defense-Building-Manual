echo "=== OSSEC DIRECTORY ACL ==="
getfacl -p /var/ossec

echo
echo "=== LOGS DIRECTORY ACL ==="
getfacl -p /var/ossec/logs

echo
echo "=== SYSTEMD SECURITY SETTINGS ==="
systemctl show wazuh-collector \
  -p ProtectSystem -p ProtectHome -p PrivateUsers \
  -p ReadOnlyPaths -p InaccessiblePaths
