echo "===== LATEST POSTGRESQL WARNING ALERT ====="
grep '"rule"' /var/ossec/logs/alerts/alerts.json \
  | grep '"id":"100104"' \
  | tail -n 3
