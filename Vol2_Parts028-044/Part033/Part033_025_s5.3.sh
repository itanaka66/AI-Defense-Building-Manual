pct exec 103 -- bash -lc '
echo "===== PROMTOOL PATH ====="
command -v promtool
echo "===== RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "RULE_CHECK_EXIT=$?"
'
