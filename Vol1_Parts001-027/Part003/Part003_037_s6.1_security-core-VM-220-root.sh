echo "===== ALERT FILE ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Path=%n' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== WAZUH USER ====="
id wazuh

echo
echo "===== ALERT DIRECTORY ====="
stat -c 'Owner=%U Group=%G Mode=%a Path=%n' \
  /var/ossec/logs \
  /var/ossec/logs/alerts

echo
echo "===== LOG ROTATION CONFIG ====="
grep -R -n -E 'alerts\.json|/var/ossec/logs' \
  /etc/logrotate.d 2>/dev/null || true
