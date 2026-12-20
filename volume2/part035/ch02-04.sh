# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 35 — Chapter 2: Testing the Rules
# Section: 2.3 Second Run
# Run on: pve
# Script 4 of chapter 2 in this part

pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RULE UNIT TEST ====="
promtool test rules /tmp/wazuh-platform-alerts.test.yml
echo "PROMTOOL_TEST_EXIT=$?"
'
