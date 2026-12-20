# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.3 What audit_request_body Really Is
# Run on: security-core VM 220 (root)
# Script 6 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=100&filter_path=hits.hits._source' | python3 -c 'import json,sys,hashlib,collections; d=json.load(sys.stdin); vals=[h.get("_source",{}).get("audit_request_body") for h in d.get("hits",{}).get("hits",[]) if "audit_request_body" in h.get("_source",{})]; hashes=collections.Counter(hashlib.sha256(v.encode()).hexdigest() for v in vals if isinstance(v,str)); print("BODY_FIELD_COUNT:",len(vals)); print("UNIQUE_VALUE_COUNT:",len(hashes)); print("VALUE_FREQUENCIES:",sorted(hashes.values(),reverse=True)); print("ALL_VALUES_IDENTICAL:",len(hashes)==1 and len(vals)>0)'
