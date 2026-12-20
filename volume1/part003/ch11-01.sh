# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.1 Checking the Waiting State
# Run on: security-core VM 220 (root)
# Script 1 of chapter 11 in this part

echo "===== ALERT FILE ====="
stat -c 'size=%s bytes modified=%y' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== COLLECTOR JOURNAL ====="
journalctl -u wazuh-collector.service \
  --since "5 minutes ago" --no-pager

echo
echo "===== STATE FILE METADATA ====="
stat -c '%U:%G %a %s bytes %n' \
  /var/lib/wazuh-collector/state.json
