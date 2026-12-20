# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 2: Checking Roles and Users with the Administrator Certificate
# Section: 2.2 The Administrator Certificate
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

find /etc/wazuh-indexer -maxdepth 3 -type f \( -iname '*admin*.pem' -o -iname '*admin*.crt' -o -iname '*admin*.key' \) -printf '%p  %m  %u:%g\n' | sort
