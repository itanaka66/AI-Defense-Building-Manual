# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 6: Checking the Collector's Runtime Environment
# Section: 6.5 Checking Whether ACLs Can Be Used
# Run on: security-core VM 220 (root)
# Script 9 of chapter 6 in this part

getfacl -p /var/ossec/logs/alerts/alerts.json
