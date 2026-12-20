# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.1 The Aggregation Does Not Work
# Run on: security-core VM 220 (root)
# Script 1 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem -w '\nHTTP_STATUS:%{http_code}\n' 'https://127.0.0.1:9200/security-auditlog-*/_search?size=0&track_total_hits=true' | python3 -c 'import json,sys; s=sys.stdin.read(); body=s.split("\nHTTP_STATUS:")[0]; status=s.split("\nHTTP_STATUS:")[-1].strip() if "\nHTTP_STATUS:" in s else "unknown"; print("HTTP_STATUS:",status); d=json.loads(body); print("TOP_LEVEL_KEYS:",list(d.keys())); print("ERROR_TYPE:",d.get("error",{}).get("type") if isinstance(d.get("error"),dict) else None); print("ERROR_REASON:",d.get("error",{}).get("reason") if isinstance(d.get("error"),dict) else None); print("HITS_KEYS:",list(d.get("hits",{}).keys()))'
