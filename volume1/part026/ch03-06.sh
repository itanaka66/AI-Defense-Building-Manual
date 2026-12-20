# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 3: Changing It Through the Audit API
# Section: 3.2 The Current Configuration
# Run on: security-core VM 220 (root)
# Script 6 of chapter 3 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/_plugins/_security/api/audit' | python3 -c 'import json,sys; d=json.load(sys.stdin); a=d["config"]["audit"]; print("log_request_body:",a.get("log_request_body")); print("exclude_sensitive_headers:",a.get("exclude_sensitive_headers")); print("enable_rest:",a.get("enable_rest")); print("enable_transport:",a.get("enable_transport")); print("disabled_rest_categories:",a.get("disabled_rest_categories")); print("disabled_transport_categories:",a.get("disabled_transport_categories")); print("ignore_users_count:",len(a.get("ignore_users",[]))); print("ignore_requests_count:",len(a.get("ignore_requests",[]))); print("ignore_headers_count:",len(a.get("ignore_headers",[]))); print("ignore_url_params_count:",len(a.get("ignore_url_params",[])))'
