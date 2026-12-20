# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.1 The Aggregation Does Not Work
# Run on: security-core VM 220 (root)
# Script 4 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_mapping' | python3 -c 'import json,sys; d=json.load(sys.stdin); m=next(iter(d.values())).get("mappings",{}).get("properties",{}); print("audit_category:",m.get("audit_category")); print("audit_request_body:",m.get("audit_request_body")); print("audit_rest_request_headers:",m.get("audit_rest_request_headers"))'
