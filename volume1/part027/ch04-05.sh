# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.2 Aggregating with keyword
# Run on: security-core VM 220 (root)
# Script 5 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem -H 'Content-Type: application/json' 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search' -d '{"size":0,"track_total_hits":true,"aggs":{"categories":{"terms":{"field":"audit_category.keyword","size":30}},"request_body_present":{"filter":{"exists":{"field":"audit_request_body"}}}}}' | python3 -c 'import json,sys; d=json.load(sys.stdin); print("ERROR_TYPE:",d.get("error",{}).get("type") if isinstance(d.get("error"),dict) else None); h=d.get("hits",{}); t=h.get("total"); print("TOTAL_EVENTS:",t.get("value") if isinstance(t,dict) else t); a=d.get("aggregations",{}); print("CATEGORIES:",{x["key"]:x["doc_count"] for x in a.get("categories",{}).get("buckets",[])}); print("REQUEST_BODY_PRESENT:",a.get("request_body_present",{}).get("doc_count"))'
