# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.5 Wazuh Indexer
# Run on: security-core VM 220 (root)
# Script 20 of chapter 5 in this part

find /etc/wazuh-indexer/certs -maxdepth 1 -type f -printf '%f\n' 2>/dev/null
