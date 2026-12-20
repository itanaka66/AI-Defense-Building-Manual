# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 3: Recovery Plan and Preparation
# Section: 3.4 Adding a Read ACL to the 19th's File
# Run on: security-core VM 220 (root)
# Script 4 of chapter 3 in this part

getfacl -p \
  /var/ossec/logs/alerts/2026/Nov \
  /var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz
