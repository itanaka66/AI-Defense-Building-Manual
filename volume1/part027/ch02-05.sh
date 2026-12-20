# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.3 What audit_request_body Really Is
# Run on: security-core VM 220 (root)
# Script 5 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=100&filter_path=hits.hits._source' | python3 -c 'import json,sys; d=json.load(sys.stdin); hs=d.get("hits",{}).get("hits",[]); n=0
for h in hs:
 s=h.get("_source",{})
 if "audit_request_body" in s:
  v=s["audit_request_body"]; n+=1
  empty=(v is None or v=="" or v=={} or v==[])
  length=len(v) if isinstance(v,(str,dict,list)) else None
  print("EVENT",n,"TIMESTAMP:",s.get("@timestamp"),"TYPE:",type(v).__name__,"IS_NULL:",v is None,"IS_EMPTY:",empty,"LENGTH:",length)
print("BODY_FIELD_EVENTS:",n)'
