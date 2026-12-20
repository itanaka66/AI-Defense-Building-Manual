# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.2 Aggregating with keyword
# Run on: security-core VM 220 (root)
# Script 6 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem -H 'Content-Type: application/json' 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search' -d '{"size":0,"aggs":{"categories":{"terms":{"field":"audit_category.keyword","size":30},"aggs":{"body_present":{"filter":{"exists":{"field":"audit_request_body"}}}}}}}' | python3 -c 'import json,sys; d=json.load(sys.stdin); print("ERROR_TYPE:",d.get("error",{}).get("type") if isinstance(d.get("error"),dict) else None); b=d.get("aggregations",{}).get("categories",{}).get("buckets",[]); [print("CATEGORY:",x["key"],"EVENTS:",x["doc_count"],"BODY_PRESENT:",x["body_present"]["doc_count"]) for x in b]'
