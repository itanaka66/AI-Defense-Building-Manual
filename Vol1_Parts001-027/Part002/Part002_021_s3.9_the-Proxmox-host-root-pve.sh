pct exec 109 -- bash -c '
systemctl restart postgresql-wazuh-filter.service

echo "===== SERVICE STATUS ====="
systemctl is-active postgresql-wazuh-filter.service

echo "===== SERVICE DETAILS ====="
systemctl status postgresql-wazuh-filter.service --no-pager -l

echo "===== OUTPUT FILE ====="
ls -l /var/log/postgresql-wazuh/events.log
'
