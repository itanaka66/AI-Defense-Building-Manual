# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.4 Counts by Category
# Run on: security-core VM 220 (root)
# Script 11 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=500&sort=@timestamp:asc&filter_path=hits.hits._source.@timestamp,hits.hits._source.audit_category,hits.hits._source.audit_request_body' | python3 -c 'import json,sys,collections; d=json.load(sys.stdin); rows=[h["_source"] for h in d.get("hits",{}).get("hits",[]) if "audit_request_body" in h.get("_source",{})]; print("EVENT_COUNT:",len(rows)); print("FIRST_TIMESTAMP:",rows[0].get("@timestamp") if rows else "none"); print("LAST_TIMESTAMP:",rows[-1].get("@timestamp") if rows else "none"); print("CATEGORIES:",dict(collections.Counter(r.get("audit_category","UNKNOWN") for r in rows)))'
