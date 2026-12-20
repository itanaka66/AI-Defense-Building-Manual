# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 1: Finding Out How the Logs Are Switched
# Section: 1.2 The List of Alert Files
# Run on: VM 220
# Script 2 of chapter 1 in this part

find /var/ossec/logs/alerts -maxdepth 2 -type f -printf '%i %s %TY-%Tm-%Td %TH:%TM:%TS %p\n' | sort -k3,4
