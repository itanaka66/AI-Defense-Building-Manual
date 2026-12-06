pct exec 109 -- bash -c '
echo "===== SERVICE STATUS ====="
systemctl status postgresql-wazuh-filter.service --no-pager

echo
echo "===== SERVICE DEFINITION ====="
systemctl cat postgresql-wazuh-filter.service

echo
echo "===== OUTPUT FILE ====="
stat -c "%U:%G %a %s bytes %n" /var/log/postgresql-wazuh/events.log
'
