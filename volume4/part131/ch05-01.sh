# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 5: Checking the Shadow DB Backup
# Run on: VM 230
# Script 1 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: inventory of backup and saved files in the shadow
# Changes: none

find /var/tmp/ai-defense-manager-shadow -type f \( -name '*.bak*' -o -name '*.pre-*' \) -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %p\n'
