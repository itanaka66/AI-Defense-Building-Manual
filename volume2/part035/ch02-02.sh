# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 35 — Chapter 2: Testing the Rules
# Section: 2.2 Adding the Expected Annotations
# Run on: pve
# Script 2 of chapter 2 in this part

pct exec 103 -- bash -lc '
echo "===== TEST FILE: ALERT EXPECTATIONS ====="
grep -n -A12 -B2 "alertname:\|exp_alerts:" /tmp/wazuh-platform-alerts.test.yml
'
