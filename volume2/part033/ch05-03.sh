# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 5: Alert Rules
# Section: 5.3 Checking the Rules
# Run on: pve
# Script 3 of chapter 5 in this part

pct exec 103 -- bash -lc '
echo "===== PROMTOOL PATH ====="
command -v promtool
echo "===== RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-collector-alerts.yml
echo "RULE_CHECK_EXIT=$?"
'
