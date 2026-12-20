# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 1: Has the Destination Been Created?
# Section: 1.3 Why It Is yellow
# Run on: security-core VM 220 (root)
# Script 3 of chapter 1 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/_cat/shards/security-auditlog-2026.11.21?format=json&h=index,shard,prirep,state,node,unassigned.reason'
