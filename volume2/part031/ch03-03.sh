# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 3: Adding a Default ACL
# Run on: VM 220
# Script 3 of chapter 3 in this part

systemctl is-active wazuh-collector.service; runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/alerts.json; echo "ALERT_READABLE=$?"
