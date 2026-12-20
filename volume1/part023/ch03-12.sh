# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.6 The Audit Output Method
# Run on: security-core VM 220 (root)
# Script 12 of chapter 3 in this part

grep -nEi 'audit|opensearch\.logs|path\.logs|plugins\.security' /etc/wazuh-indexer/opensearch.yml
