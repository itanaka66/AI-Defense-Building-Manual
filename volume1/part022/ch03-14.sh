# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.6 Configuration Files and Backups
# Run on: VM 220
# Script 14 of chapter 3 in this part

find /etc/wazuh-indexer -maxdepth 3 -type f \( -iname '*internal_users*' -o -iname '*roles*' -o -iname '*security*' \) -printf '%p\n' | sort
