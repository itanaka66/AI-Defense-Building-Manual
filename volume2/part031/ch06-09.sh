# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 6: Checks Before Waiting for the Switch
# Section: 6.3 The Baseline Just Before the Switch
# Run on: VM 220
# Script 9 of chapter 6 in this part

echo "===== DAILY JSON FILES ====="
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -name 'ossec-alerts-*.json*' -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
echo "===== CURRENT ALERT FILE ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
