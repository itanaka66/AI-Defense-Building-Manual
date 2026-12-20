# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 4: Confirming with Aggregations
# Section: 4.3 The Shape of the 17
# Run on: security-core VM 220 (root)
# Script 7 of chapter 4 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem -H 'Content-Type: application/json' 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search' -d '{"size":20,"_source":["audit_category","audit_request_body"],"query":{"bool":{"filter":[{"term":{"audit_category.keyword":"COMPLIANCE_INTERNAL_CONFIG_READ"}},{"exists":{"field":"audit_request_body"}}]}}}' | python3 -c 'import json,sys; d=json.load(sys.stdin); h=d.get("hits",{}).get("hits",[]); print("SAMPLED_DOCS:",len(h)); import collections; stats=collections.Counter(); keys=collections.Counter(); shapes=collections.Counter(); 
for x in h:
 v=x.get("_source",{}).get("audit_request_body")
 if isinstance(v,str):
  stats[len(v)]+=1
  try:
   import json as j
   o=j.loads(v); shapes[type(o).__name__]+=1
   if isinstance(o,dict): keys[tuple(sorted(o.keys()))]+=1
  except Exception: shapes["invalid_json"]+=1
 else: shapes[type(v).__name__]+=1
print("LENGTH_COUNTS:",dict(stats)); print("JSON_SHAPES:",dict(shapes)); print("TOP_LEVEL_KEY_SETS:",{str(k):v for k,v in keys.items()})'
