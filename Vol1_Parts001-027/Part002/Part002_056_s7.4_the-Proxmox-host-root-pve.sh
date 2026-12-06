pct exec 109 -- bash -c '
echo "===== FILTER SCRIPT ====="
sed -n "1,240p" /usr/local/sbin/postgresql-wazuh-filter.py

echo
echo "===== FILTER SERVICE ====="
systemctl is-active postgresql-wazuh-filter.service

echo
echo "===== FILTER OUTPUT PERMISSIONS ====="
stat -c "%U:%G %a %n" \
  /var/log/postgresql-wazuh \
  /var/log/postgresql-wazuh/events.log
'
