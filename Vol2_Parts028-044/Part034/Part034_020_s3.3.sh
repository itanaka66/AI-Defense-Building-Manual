echo "===== LOCK IMPLEMENTATION ====="
sed -n '35,110p' /var/ossec/bin/wazuh-control

echo "===== STATUS FUNCTION ====="
sed -n '180,235p' /var/ossec/bin/wazuh-control

echo "===== LOCK FILE STATE ====="
ls -la /var/ossec/var/run/wazuh-control* \
  /var/ossec/var/run/*.lock 2>/dev/null
