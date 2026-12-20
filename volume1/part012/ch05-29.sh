# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 5: Investigating Integration with Wazuh
# Section: 5.6 The Indexer's Security Settings
# Run on: security-core VM 220 (root)
# Script 29 of chapter 5 in this part

grep -E '^[a-zA-Z0-9_.-]+:' /etc/wazuh-indexer/opensearch-security/roles.yml
