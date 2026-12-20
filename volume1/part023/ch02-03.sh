# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 2: Checking Roles and Users with the Administrator Certificate
# Section: 2.2 The Administrator Certificate
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

find /etc/wazuh-indexer/certs -maxdepth 1 -type f -printf '%f  %m  %u:%g\n' | sort
