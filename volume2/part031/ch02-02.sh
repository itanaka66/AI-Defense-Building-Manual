# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 2: Why the Collector Could Not Read After the Switch
# Section: 2.2 Checking the ACL
# Run on: VM 220
# Script 2 of chapter 2 in this part

getfacl -p /var/ossec/logs/alerts /var/ossec/logs/alerts/alerts.json /var/ossec/logs/alerts/2026/Nov/ossec-alerts-21.json
