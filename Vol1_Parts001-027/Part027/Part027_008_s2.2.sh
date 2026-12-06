curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=100&filter_path=hits.hits._source' | python3 -c 'import json,sys; d=json.load(sys.stdin); hs=d.get("hits",{}).get("hits",[]); n=0
for h in hs:
 s=h.get("_source",{}); ks=[k for k in s if any(x in k.lower() for x in ("request_body","requestbody","payload"))]
 if ks:
  n+=1
  print("EVENT",n,"TIMESTAMP:",s.get("@timestamp"),"CATEGORY:",s.get("audit_category"),"MATCHING_FIELD_NAMES:",ks)
print("MATCHING_EVENTS:",n,"SCANNED:",len(hs))'
