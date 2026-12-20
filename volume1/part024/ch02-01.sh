# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 2: Reading the Security Plugin's Code
# Section: 2.1 The Plugin Files
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

grep -RniE 'auditlog6|internal_opensearch|audit.*index|index.*audit' /usr/share/wazuh-indexer/plugins/opensearch-security 2>/dev/null | head -n 40
