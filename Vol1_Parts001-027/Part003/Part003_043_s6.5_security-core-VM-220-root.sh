echo "===== ACL UTILITIES ====="
command -v getfacl || true
command -v setfacl || true

echo
echo "===== FILESYSTEM ====="
findmnt -T /var/ossec/logs/alerts/alerts.json \
  -o TARGET,FSTYPE,OPTIONS

echo
echo "===== CURRENT ACL ====="
if command -v getfacl >/dev/null 2>&1; then
    getfacl -p /var/ossec/logs
    getfacl -p /var/ossec/logs/alerts
    getfacl -p /var/ossec/logs/alerts/alerts.json
fi
