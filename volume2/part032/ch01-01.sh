# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 1: Confirming the Actual Switch
# Section: 1.1 The New File
# Run on: VM 220
# Script 1 of chapter 1 in this part

echo "===== DAILY JSON FILES ====="
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -name 'ossec-alerts-*.json*' -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
echo "===== CURRENT ALERT FILE ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
