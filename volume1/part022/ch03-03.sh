# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.1 Configuration Files on Disk
# Run on: VM 220
# Script 3 of chapter 3 in this part

find /etc/wazuh-indexer/opensearch-security -maxdepth 2 -type f -printf '%f\n' | sort
