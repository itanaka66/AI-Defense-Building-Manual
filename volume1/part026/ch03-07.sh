# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 3: Changing It Through the Audit API
# Section: 3.2 The Current Configuration
# Run on: security-core VM 220 (root)
# Script 7 of chapter 3 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/_plugins/_security/api/audit' | python3 -c 'import json,sys; d=json.load(sys.stdin); c=d.get("config",{}); print("config_keys:",list(c)); print("audit_is_object:",isinstance(c.get("audit"),dict)); print("audit_pointer_value:",c.get("audit",{}).get("log_request_body")); print("readonly_paths:",d.get("_readonly"))'
