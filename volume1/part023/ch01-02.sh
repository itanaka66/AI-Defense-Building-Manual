# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 1: Audit Log Settings
# Section: 1.2 audit.yml
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

grep -nEi -A 3 -B 2 'audit|compliance|external_config|enabled|log4j' /etc/wazuh-indexer/opensearch-security/audit.yml
