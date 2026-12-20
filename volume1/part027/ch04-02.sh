# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.1 The Aggregation Does Not Work
# Run on: security-core VM 220 (root)
# Script 2 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/_cat/indices/security-auditlog-*?format=json&h=index,docs.count,status' | python3 -c 'import json,sys; d=json.load(sys.stdin); print("INDEX_COUNT:",len(d)); [print("INDEX:",x.get("index"),"DOCS:",x.get("docs.count"),"STATUS:",x.get("status")) for x in d]'
