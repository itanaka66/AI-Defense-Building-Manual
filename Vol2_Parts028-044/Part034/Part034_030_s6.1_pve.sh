pct exec 103 -- bash -lc '
echo "===== EXISTING WAZUH COLLECTOR RULES ====="
cat /etc/prometheus/rules/wazuh-collector-alerts.yml

echo
echo "===== REGISTERED RULE FILES ====="
grep -n -A5 -B2 "rule_files:" /etc/prometheus/prometheus.yml
'
