# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.1 The Aggregation Does Not Work
# Run on: security-core VM 220 (root)
# Script 3 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem -H 'Content-Type: application/json' 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search' -d '{"size":0,"track_total_hits":true,"aggs":{"categories":{"terms":{"field":"audit_category","size":30}}}}' | python3 -c 'import json,sys; d=json.load(sys.stdin); print("TOP_LEVEL_KEYS:",list(d)); print("ERROR:",d.get("error")); h=d.get("hits"); print("HITS_TYPE:",type(h).__name__); print("HITS_TOTAL:",h.get("total") if isinstance(h,dict) else None); print("AGGREGATIONS_TYPE:",type(d.get("aggregations")).__name__); print("AGGREGATION_KEYS:",list(d.get("aggregations",{})) if isinstance(d.get("aggregations"),dict) else None); print("SHARDS:",d.get("_shards"))'
