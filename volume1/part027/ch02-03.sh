# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.2 All Events
# Run on: security-core VM 220 (root)
# Script 3 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=100&filter_path=hits.hits._source' | python3 -c 'import json,sys,collections; d=json.load(sys.stdin); hs=d.get("hits",{}).get("hits",[]); body=[]; sensitive=[]; params=collections.Counter(); cats=collections.Counter(); headers=collections.Counter(); [cats.update([h.get("_source",{}).get("audit_category","UNKNOWN")]) for h in hs]; 
for h in hs:
 s=h.get("_source",{}); 
 for k in s:
  if any(x in k.lower() for x in ("request_body","requestbody","payload")): body.append(k)
 hd=s.get("audit_rest_request_headers",{}); 
 if isinstance(hd,dict):
  for k in hd:
   headers[k.lower()]+=1
   if k.lower() in ("authorization","proxy-authorization","cookie","set-cookie"): sensitive.append(k)
 p=s.get("audit_rest_request_params",{})
 if isinstance(p,dict): params.update(p.keys())
print("EVENTS_SCANNED:",len(hs)); print("BODY_FIELD_EVENT_COUNT:",len(body)); print("SENSITIVE_HEADER_EVENT_COUNT:",len(sensitive)); print("HEADER_NAME_COUNTS:",dict(headers)); print("PARAMETER_NAME_COUNTS:",dict(params)); print("AUDIT_CATEGORY_COUNTS:",dict(cats))'
