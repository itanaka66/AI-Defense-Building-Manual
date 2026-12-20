# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 7: A Dedicated User and Read-Only Permissions
# Section: 7.3 Setting Read-Only ACLs
# Run on: security-core VM 220 (root)
# Script 6 of chapter 7 in this part

find /var/ossec/logs/alerts -mindepth 1 -maxdepth 2 -name '.*' -prune -o -type d \
  -exec setfacl -m u:wazuh-collector:r-x,d:u::rwx,d:u:wazuh-collector:r-x,d:g::r-x,d:m::r-x,d:o::--- {} +
getfacl -p /var/ossec/logs/alerts/*/ /var/ossec/logs/alerts/*/*/
