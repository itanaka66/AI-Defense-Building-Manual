# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 3: Applying to the Indexer
# Section: 3.4 Applying
# Run on: security-core VM 220 (root)
# Script 5 of chapter 3 in this part

OPENSEARCH_JAVA_HOME=/usr/share/wazuh-indexer/jdk /usr/share/wazuh-indexer/plugins/opensearch-security/tools/securityadmin.sh -h 127.0.0.1 -p 9200 -cacert /etc/wazuh-indexer/certs/root-ca.pem -cert /etc/wazuh-indexer/certs/admin.pem -key /etc/wazuh-indexer/certs/admin-key.pem -f /root/ai_defense_merged_internalusers.yml -t internalusers
