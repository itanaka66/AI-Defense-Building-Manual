# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.3 What audit_request_body Really Is
# Run on: security-core VM 220 (root)
# Script 7 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=100&filter_path=hits.hits._source' | python3 -c 'import json,sys; d=json.load(sys.stdin); vals=[h["_source"]["audit_request_body"] for h in d.get("hits",{}).get("hits",[]) if "audit_request_body" in h.get("_source",{})]; v=vals[0] if vals else ""; print("LENGTH:",len(v)); print("ASCII_ONLY:",v.isascii()); print("ALPHANUMERIC_ONLY:",v.isalnum()); print("JSON_PARSEABLE:",end=" "); 
try: json.loads(v); print("yes")
except Exception: print("no")
print("HAS_WHITESPACE:",any(c.isspace() for c in v)); print("HAS_BRACES:",any(c in "{}[]" for c in v)); print("HAS_COLON:",":" in v); print("HAS_QUOTES:",any(c in chr(34)+chr(39) for c in v))'
