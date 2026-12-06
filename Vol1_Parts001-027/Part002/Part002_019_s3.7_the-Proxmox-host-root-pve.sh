pct exec 109 -- bash -c '
systemctl enable --now postgresql-wazuh-filter.service

echo "===== SERVICE STATUS ====="
systemctl status postgresql-wazuh-filter.service --no-pager -l

echo "===== FILTER OUTPUT ====="
ls -l /var/log/postgresql-wazuh/events.log

echo "===== RECENT SERVICE LOG ====="
journalctl -u postgresql-wazuh-filter.service -n 10 --no-pager
'
