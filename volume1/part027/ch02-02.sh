# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.1 One Sample
# Run on: security-core VM 220 (root)
# Script 2 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=1&filter_path=hits.hits._source.audit_rest_request_headers,hits.hits._source.audit_rest_request_params' | python3 -c 'import json,sys; d=json.load(sys.stdin); h=d.get("hits",{}).get("hits",[]); s=h[0].get("_source",{}) if h else {}; headers=s.get("audit_rest_request_headers"); params=s.get("audit_rest_request_params"); print("HEADER_FIELD_TYPE:",type(headers).__name__); print("HEADER_NAMES:",sorted(headers.keys()) if isinstance(headers,dict) else "not a map"); print("PARAM_FIELD_TYPE:",type(params).__name__); print("PARAM_NAMES:",sorted(params.keys()) if isinstance(params,dict) else "not a map")'
