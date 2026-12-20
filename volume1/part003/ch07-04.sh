# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.3 Setting Read-Only ACLs
# Run on: security-core VM 220 (root)
# Script 4 of chapter 7 in this part

setfacl -m u:wazuh-collector:--x /var/ossec/logs
setfacl -m u:wazuh-collector:--x /var/ossec/logs/alerts
setfacl -m u:wazuh-collector:r-- /var/ossec/logs/alerts/alerts.json
setfacl -m d:u:wazuh-collector:r-x /var/ossec/logs/alerts
