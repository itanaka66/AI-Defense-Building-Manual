# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 6: Alert Rules for the Wazuh Platform
# Section: 6.1 The Current Rules
# Run on: pve
# Script 1 of chapter 6 in this part

pct exec 103 -- bash -lc '
echo "===== EXISTING WAZUH COLLECTOR RULES ====="
cat /etc/prometheus/rules/wazuh-collector-alerts.yml

echo
echo "===== REGISTERED RULE FILES ====="
grep -n -A5 -B2 "rule_files:" /etc/prometheus/prometheus.yml
'
