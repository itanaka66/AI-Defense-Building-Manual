# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.6 Configuration Files and Backups
# Run on: VM 220
# Script 12 of chapter 3 in this part

find /etc/wazuh-indexer/opensearch-security -maxdepth 1 -type f -printf '%f  %TY-%Tm-%Td %TH:%TM  %m\n' | sort
