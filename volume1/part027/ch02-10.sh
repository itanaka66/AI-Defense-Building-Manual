# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.4 Counts by Category
# Run on: security-core VM 220 (root)
# Script 10 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=500&sort=@timestamp:desc&filter_path=hits.hits._source' | python3 -c 'import json,sys,collections; d=json.load(sys.stdin); hits=d.get("hits",{}).get("hits",[]); counts=collections.Counter(); body_counts=collections.Counter(); samples=collections.Counter(); 
for h in hits:
 s=h.get("_source",{}); c=s.get("audit_category","UNKNOWN"); counts[c]+=1
 if "audit_request_body" in s: body_counts[c]+=1
print("SCANNED_EVENTS:",len(hits)); print("CATEGORY_COUNTS:",dict(sorted(counts.items()))); print("BODY_FIELD_COUNTS_BY_CATEGORY:",dict(sorted(body_counts.items()))); print("BODY_FIELD_TOTAL:",sum(body_counts.values())); print("NON_COMPLIANCE_BODY_EVENTS:",sum(n for c,n in body_counts.items() if not c.startswith("COMPLIANCE_")))'
