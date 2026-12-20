# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 6: Checking the Collector's Runtime Environment
# Section: 6.1 Checking the Alert File Permissions
# Run on: security-core VM 220 (root)
# Script 1 of chapter 6 in this part

echo "===== ALERT FILE ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Path=%n' \
  /var/ossec/logs/alerts/alerts.json

echo
echo "===== WAZUH USER ====="
id wazuh

echo
echo "===== ALERT DIRECTORY ====="
stat -c 'Owner=%U Group=%G Mode=%a Path=%n' \
  /var/ossec/logs \
  /var/ossec/logs/alerts

echo
echo "===== LOG ROTATION CONFIG ====="
grep -R -n -E 'alerts\.json|/var/ossec/logs' \
  /etc/logrotate.d 2>/dev/null || true
