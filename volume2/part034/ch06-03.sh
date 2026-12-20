# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 6: Alert Rules for the Wazuh Platform
# Section: 6.3 Checking and Loading
# Run on: pve
# Script 3 of chapter 6 in this part

pct exec 103 -- bash -lc '
echo "===== PLATFORM RULE VALIDATION ====="
promtool check rules /etc/prometheus/rules/wazuh-platform-alerts.yml
echo "PLATFORM_RULE_EXIT=$?"

echo
echo "===== FULL PROMETHEUS CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
echo "CONFIG_EXIT=$?"
'
