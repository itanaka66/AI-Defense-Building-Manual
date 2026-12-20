# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.3 What audit_request_body Really Is
# Run on: security-core VM 220 (root)
# Script 8 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=100&filter_path=hits.hits._source' | python3 -c 'import json,sys; d=json.load(sys.stdin); vals=[h["_source"]["audit_request_body"] for h in d.get("hits",{}).get("hits",[]) if "audit_request_body" in h.get("_source",{})]; v=json.loads(vals[0]) if vals else None; print("PARSED_TYPE:",type(v).__name__); print("TOP_LEVEL_KEYS:",sorted(v.keys()) if isinstance(v,dict) else "not_object"); 
for k,x in (v.items() if isinstance(v,dict) else []): print("FIELD:",k,"TYPE:",type(x).__name__,"LENGTH:",len(x) if isinstance(x,(str,dict,list)) else "n/a","NESTED_KEYS:",sorted(x.keys()) if isinstance(x,dict) else "n/a")'
