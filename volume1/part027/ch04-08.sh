# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.4 Matching Settings and Logs
# Run on: security-core VM 220 (root)
# Script 8 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/_plugins/_security/api/audit' | python3 -c 'import json,sys; d=json.load(sys.stdin); c=d.get("config",{}); a=c.get("audit",{}); m=c.get("compliance",{}); print("AUDIT_ENABLED:",c.get("enabled")); print("LOG_REQUEST_BODY:",a.get("log_request_body")); print("EXCLUDE_SENSITIVE_HEADERS:",a.get("exclude_sensitive_headers")); print("REST_ENABLED:",a.get("enable_rest")); print("TRANSPORT_ENABLED:",a.get("enable_transport")); print("COMPLIANCE_ENABLED:",m.get("enabled")); print("COMPLIANCE_READ_METADATA_ONLY:",m.get("read_metadata_only")); print("COMPLIANCE_WRITE_METADATA_ONLY:",m.get("write_metadata_only"))'
