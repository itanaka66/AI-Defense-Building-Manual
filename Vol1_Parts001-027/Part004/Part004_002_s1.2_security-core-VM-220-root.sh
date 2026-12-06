echo "===== ALERT LOG FILES ====="
ls -lah /var/ossec/logs/alerts/

echo
echo "===== LOGROTATE CONFIG REFERENCES ====="
grep -RniE 'alerts\.json|/var/ossec/logs' \
  /etc/logrotate.conf \
  /etc/logrotate.d/ \
  2>/dev/null

echo
echo "===== ALERT FILE INODE ====="
stat -c 'File=%n Inode=%i Size=%s Modified=%y' \
  /var/ossec/logs/alerts/alerts.json
