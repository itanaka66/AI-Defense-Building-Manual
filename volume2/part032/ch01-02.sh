# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 1: Confirming the Actual Switch
# Section: 1.2 ACL and Reading
# Run on: VM 220
# Script 2 of chapter 1 in this part

echo "===== NEW FILE ACL ====="
getfacl -p /var/ossec/logs/alerts/2026/Nov/ossec-alerts-22.json
echo "===== COLLECTOR READ TEST ====="
runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/2026/Nov/ossec-alerts-22.json
echo "COLLECTOR_READ_TEST_EXIT=$?"
echo "===== CURRENT ALERT LINK ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
