# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 2: What Is Being Saved
# Section: 2.1 One Sample
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/security-auditlog-2026.11.21/_search?size=1&filter_path=hits.hits._source' | python3 -c 'import json,sys; d=json.load(sys.stdin); h=d.get("hits",{}).get("hits",[]); print("SAMPLE_COUNT:",len(h)); s=h[0].get("_source",{}) if h else {}; print("TOP_LEVEL_FIELDS:",sorted(s)); print("BODY_FIELD_NAMES:",sorted(k for k in s if any(x in k.lower() for x in ("body","payload","request"))))'
