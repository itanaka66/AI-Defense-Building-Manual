# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.3 Log Files
# Run on: security-core VM 220 (root)
# Script 4 of chapter 3 in this part

find /var/log/wazuh-indexer -maxdepth 2 -type f -printf '%f  %m  %u:%g\n' 2>/dev/null | sort
