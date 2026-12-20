# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.6 The Audit Output Method
# Run on: security-core VM 220 (root)
# Script 13 of chapter 3 in this part

grep -RniE 'plugins\.security\.audit\.type|internal_opensearch|external_opensearch|audit.*type' /etc/wazuh-indexer /usr/share/wazuh-indexer 2>/dev/null | head -80
