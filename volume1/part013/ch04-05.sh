# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 4: Confirming What Was Applied
# Section: 4.4 What Can Be Read
# Run on: security-core VM 220 (root)
# Script 5 of chapter 4 in this part

curl -fsS --cacert /etc/wazuh-indexer/certs/root-ca.pem \
  --cert /etc/wazuh-indexer/certs/admin.pem \
  --key /etc/wazuh-indexer/certs/admin-key.pem \
  'https://127.0.0.1:9200/_cat/indices/wazuh-*?h=index&s=index'
