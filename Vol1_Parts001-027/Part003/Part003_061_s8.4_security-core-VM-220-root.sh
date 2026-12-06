echo "===== ALERT DIRECTORY FILES ====="
find /var/ossec/logs/alerts \
  -maxdepth 1 -type f \
  -printf '%f | inode=%i | size=%s | modified=%TY-%Tm-%Td %TH:%TM:%TS\n' \
  | sort

echo
echo "===== ALERT FILE STATUS ====="
stat -c 'inode=%i size=%s owner=%U:%G mode=%a modified=%y' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== WAZUH ROTATION SETTINGS ====="
grep -E '^(analysisd\.min_rotate_interval|monitord\.rotate_log|monitord\.size_rotate)=' \
  /var/ossec/etc/internal_options.conf

echo
echo "===== ALERT OUTPUT SETTINGS ====="
grep -nE 'jsonout_output|alerts_log|logall_json|log_alert_level' \
  /var/ossec/etc/ossec.conf
