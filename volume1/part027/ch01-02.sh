# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 1: Has the Destination Been Created?
# Section: 1.2 The Audit Log Index
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/_cat/indices?format=json&h=index,health,status,docs.count,store.size' | python3 -c 'import json,sys; d=json.load(sys.stdin); rows=[x for x in d if "audit" in x.get("index","").lower()]; print("AUDIT_INDEX_COUNT:",len(rows)); [print(x) for x in rows]'
