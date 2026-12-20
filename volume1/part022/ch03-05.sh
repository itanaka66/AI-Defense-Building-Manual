# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.1 Configuration Files on Disk
# Run on: VM 220
# Script 5 of chapter 3 in this part

sed -n '1,260p' /etc/wazuh-indexer/opensearch-security/roles.yml && printf '\n--- ROLE MAPPINGS ---\n' && sed -n '1,260p' /etc/wazuh-indexer/opensearch-security/roles_mapping.yml
