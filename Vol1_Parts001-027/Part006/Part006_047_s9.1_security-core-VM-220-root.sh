echo "=== LOGROTATE CONFIGURATION ==="
grep -RniE 'wazuh|alerts|ossec' \
  /etc/logrotate.conf /etc/logrotate.d 2>/dev/null || true

echo
echo "=== RELATED TIMERS ==="
systemctl list-timers --all --no-pager \
  | grep -Ei 'wazuh|logrotate|ossec' || true

echo
echo "=== RELATED CRON JOBS ==="
grep -RniE 'wazuh|alerts|ossec|logrotate' \
  /etc/cron.d /etc/cron.daily /etc/cron.hourly \
  /var/spool/cron/crontabs 2>/dev/null || true

echo
echo "=== ALERT DIRECTORY STRUCTURE ==="
find /var/ossec/logs/alerts \
  -maxdepth 4 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %p\n' \
  2>/dev/null | sort | tail -60
