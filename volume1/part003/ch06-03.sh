# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 6: Checking the Collector's Runtime Environment
# Section: 6.3 Checking the Rotation Method
# Run on: security-core VM 220 (root)
# Script 3 of chapter 6 in this part

echo "===== WAZUH LOG ROTATION SETTINGS ====="
grep -R -n -E 'max_output_size|rotate|alerts\.json|log_size' \
  /var/ossec/etc /etc/logrotate.conf /etc/logrotate.d \
  2>/dev/null | head -80

echo
echo "===== SYSTEMD VERSION ====="
systemd --version | head -1

echo
echo "===== ALERT FILE DETAILS ====="
ls -li /var/ossec/logs/alerts/alerts.json
