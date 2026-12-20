# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 28 — Chapter 2: The Collector Had Stopped
# Section: 2.3 Adding a Read ACL
# Run on: security-core VM 220 (root)
# Script 7 of chapter 2 in this part

setfacl -m u:wazuh-collector:r-- /var/ossec/logs/alerts/alerts.json
