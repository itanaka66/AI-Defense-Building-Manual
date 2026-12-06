pct exec 103 -- bash -lc '
echo "===== TEST FILE: ALERT EXPECTATIONS ====="
grep -n -A12 -B2 "alertname:\|exp_alerts:" /tmp/wazuh-platform-alerts.test.yml
'
