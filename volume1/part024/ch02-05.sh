# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.2 Is the Output Destination Specified in a Configuration File?
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

grep -RniE 'plugins\.security\.audit\.(type|config\.type|config\.index)|audit\.type|auditlog6|internal_opensearch|external_opensearch' /etc/wazuh-indexer /etc/default 2>/dev/null
