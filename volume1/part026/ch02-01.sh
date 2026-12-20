# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 2: Checking Whether the Document Exists
# Section: 2.1 The Administrator Certificate
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

find /etc/wazuh-indexer -maxdepth 3 -type f \( -iname '*admin*.pem' -o -iname '*root-ca*.pem' -o -iname '*admin*.crt' -o -iname '*admin*.key' \) -printf '%p\n'
