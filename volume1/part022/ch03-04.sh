# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.1 Configuration Files on Disk
# Run on: VM 220
# Script 4 of chapter 3 in this part

awk '/^[^[:space:]#][^:]*:/{name=$1; sub(/:$/,"",name); if(name!="") print name}' /etc/wazuh-indexer/opensearch-security/internal_users.yml
