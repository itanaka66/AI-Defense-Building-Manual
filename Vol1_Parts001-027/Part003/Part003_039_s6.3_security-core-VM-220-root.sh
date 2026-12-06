echo "===== WAZUH LOG ROTATION SETTINGS ====="
grep -R -n -E 'max_output_size|rotate|alerts\.json|log_size' \
  /var/ossec/etc /etc/logrotate.conf /etc/logrotate.d \
  2>/dev/null | head -80

echo
echo "===== SYSTEMD VERSION ====="
systemd --version | head -1

echo
echo "===== ALERT FILE DETAILS ====="
ls -li /var/ossec/logs/alerts/alerts.json
