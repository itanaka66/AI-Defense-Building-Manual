# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 4: Setting It and Restarting
# Section: 4.2 Backup
# Run on: security-core VM 220 (root)
# Script 2 of chapter 4 in this part

cp -a /etc/wazuh-indexer/opensearch.yml "/etc/wazuh-indexer/opensearch.yml.pre-audit-$(date +%Y%m%d-%H%M%S)"
