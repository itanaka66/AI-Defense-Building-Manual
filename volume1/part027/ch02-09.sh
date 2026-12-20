# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.3 What audit_request_body Really Is
# Run on: security-core VM 220 (root)
# Script 9 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=100&filter_path=hits.hits._source' | python3 -c 'import json,sys; d=json.load(sys.stdin); vals=[json.loads(h["_source"]["audit_request_body"]) for h in d.get("hits",{}).get("hits",[]) if "audit_request_body" in h.get("_source",{})]; x=vals[0].get("field_names",[]) if vals else []; print("FIELD_NAMES_COUNT:",len(x)); print("ELEMENT_TYPES:",[type(v).__name__ for v in x]); print("ELEMENT_LENGTHS:",[len(v) if isinstance(v,(str,dict,list)) else None for v in x]); print("ALL_15_EVENTS_SAME_STRUCTURE:",all(v==vals[0] for v in vals))'
