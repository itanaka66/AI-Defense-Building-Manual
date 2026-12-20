# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 3: Adding a Default ACL
# Run on: VM 220
# Script 1 of chapter 3 in this part

setfacl -m d:u::rwx,d:u:wazuh-collector:r-x,d:g::r-x,d:m::r-x,d:o::--- /var/ossec/logs/alerts/2026 /var/ossec/logs/alerts/2026/Nov
