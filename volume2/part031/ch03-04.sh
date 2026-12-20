# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 3: Adding a Default ACL
# Run on: VM 220
# Script 4 of chapter 3 in this part

find /var/ossec/logs/alerts -mindepth 1 -maxdepth 2 -name '.*' -prune -o -type d \
  -exec setfacl -m u:wazuh-collector:r-x,d:u::rwx,d:u:wazuh-collector:r-x,d:g::r-x,d:m::r-x,d:o::--- {} +
getfacl -p /var/ossec/logs/alerts/*/ /var/ossec/logs/alerts/*/*/
