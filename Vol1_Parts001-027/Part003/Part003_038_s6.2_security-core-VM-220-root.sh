echo "===== WAZUH ALERT CONFIG ====="
grep -n -A 12 -B 4 -E 'alerts_log|log_alert_level|jsonout_output' \
  /var/ossec/etc/ossec.conf

echo
echo "===== ALERT FILES ====="
find /var/ossec/logs/alerts -maxdepth 1 -type f \
  -printf '%f | %s bytes | %TY-%Tm-%Td %TH:%TM\n' \
  | sort

echo
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager
