# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 1: Audit Log Settings
# Section: 1.1 Audit Log Files
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

find /var/log/wazuh-indexer -maxdepth 2 -type f \( -iname '*audit*' -o -iname '*security*' \) -printf '%p  %TY-%Tm-%Td %TH:%TM  %s bytes\n' 2>/dev/null | sort
