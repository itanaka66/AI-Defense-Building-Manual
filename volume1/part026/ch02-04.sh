# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 2: Checking Whether the Document Exists
# Section: 2.3 The Values in the Audit API
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/_plugins/_security/api/audit' | python3 -c 'import json,sys; d=json.load(sys.stdin); print("log_request_body =",d["config"]["audit"].get("log_request_body","<not found>"))'
