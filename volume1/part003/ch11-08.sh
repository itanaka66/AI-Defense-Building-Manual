# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.4 Generating a Real Alert
# Run on: security-core VM 220 (root)
# Script 8 of chapter 11 in this part

echo "===== LATEST POSTGRESQL WARNING ALERT ====="
grep '"rule"' /var/ossec/logs/alerts/alerts.json \
  | grep '"id":"100104"' \
  | tail -n 3
