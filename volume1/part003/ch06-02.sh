# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 6: Checking the Collector's Runtime Environment
# Section: 6.2 Checking the Alert Output Settings
# Run on: security-core VM 220 (root)
# Script 2 of chapter 6 in this part

echo "===== WAZUH ALERT CONFIG ====="
grep -n -A 12 -B 4 -E 'alerts_log|log_alert_level|jsonout_output' \
  /var/ossec/etc/ossec.conf

echo
echo "===== ALERT FILES ====="
find /var/ossec/logs/alerts -maxdepth 1 -type f \
  -printf '%f | %s bytes | %TY-%Tm-%Td %TH:%TM\n' \
  | sort

echo
echo "===== WAZUH MANAGER STATUS ====="
systemctl is-active wazuh-manager
