echo "===== ALERT FILE ====="
stat -c 'size=%s bytes modified=%y' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== COLLECTOR JOURNAL ====="
journalctl -u wazuh-collector.service \
  --since "5 minutes ago" --no-pager

echo
echo "===== STATE FILE METADATA ====="
stat -c '%U:%G %a %s bytes %n' \
  /var/lib/wazuh-collector/state.json
