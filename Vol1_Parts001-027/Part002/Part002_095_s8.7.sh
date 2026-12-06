pct exec 109 -- bash -c '
echo "===== FILTER SERVICE ====="
systemctl is-active postgresql-wazuh-filter.service

echo
echo "===== FILTER PROCESS ====="
ps -eo pid,etime,rss,args | grep "[p]ostgresql-wazuh-filter.py"

echo
echo "===== SANITIZED EVENTS ====="
tail -n 15 /var/log/postgresql-wazuh/events.log

echo
echo "===== OUTPUT PERMISSIONS ====="
stat -c "%U:%G %a %s bytes %n" /var/log/postgresql-wazuh/events.log
'
