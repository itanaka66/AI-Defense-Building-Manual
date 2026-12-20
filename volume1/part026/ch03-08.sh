# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 3: Changing It Through the Audit API
# Section: 3.3 PATCH
# Run on: security-core VM 220 (root)
# Script 8 of chapter 3 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem -X PATCH 'https://127.0.0.1:9200/_plugins/_security/api/audit' -H 'Content-Type: application/json' -d '[{"op":"replace","path":"/config/audit/log_request_body","value":false}]' -w '\nHTTP_STATUS:%{http_code}\n'
