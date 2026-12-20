# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 1: Isolating Why There Are 0 Events
# Section: 1.2 Querying the Indexer Directly
# Run on: VM 220
# Script 4 of chapter 1 in this part

set -euo pipefail

echo "===== INDEXER DIRECT READ-ONLY QUERY: LAST 24 HOURS ====="

systemd-run --quiet --wait --pipe --collect \
  --property=User=ai-defense-relay \
  --property=Group=ai-defense-relay \
  --property=LoadCredential=relay-token:/etc/credstore/ai-defense-relay-token \
  --property=LoadCredential=indexer-password:/etc/credstore/ai-defense-indexer-password \
  --property=LoadCredential=indexer-ca:/etc/credstore/ai-defense-indexer-ca \
  /usr/bin/python3 -c '
import os, json, ssl, base64, urllib.request, urllib.error
from pathlib import Path

d = Path(os.environ["CREDENTIALS_DIRECTORY"])
password = (d / "indexer-password").read_text().strip()
auth = "Basic " + base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

query = {
    "size": 100,
    "track_total_hits": True,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": [
        "timestamp", "rule.id", "rule.level", "rule.description",
        "rule.groups", "decoder.name", "agent.id", "agent.name",
        "data.srcip", "data.dstip"
    ],
    "query": {"range": {"timestamp": {"gte": "now-1440m"}}}
}

req = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=json.dumps(query).encode(),
    headers={
        "Authorization": auth,
        "Content-Type": "application/json",
        "Accept": "application/json"
    },
    method="POST"
)

try:
    ctx = ssl.create_default_context(cafile=str(d / "indexer-ca"))
    with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
        payload = json.loads(r.read())
        hits = payload.get("hits", {}).get("hits", [])
        total = payload.get("hits", {}).get("total", 0)
        if isinstance(total, dict):
            total = total.get("value", 0)

    def has_path(source, path):
        value = source
        for key in path.split("."):
            if not isinstance(value, dict) or key not in value:
                return False
            value = value[key]
        return value is not None and value != ""

    sources = [
        h.get("_source", {}) for h in hits
        if isinstance(h, dict) and isinstance(h.get("_source"), dict)
    ]

    print("INDEXER_HTTP=200")
    print(f"TOTAL_MATCHES={total}")
    print(f"RETURNED_HITS={len(sources)}")
    for field in ("agent.name", "data.srcip", "data.dstip"):
        count = sum(has_path(s, field) for s in sources)
        print(f"{field.replace(chr(46), chr(95)).upper()}_PRESENT={count}")

except urllib.error.HTTPError as e:
    print(f"INDEXER_HTTP={e.code}")
    print("INDEXER_QUERY=FAILED")
except Exception as e:
    print("INDEXER_QUERY=FAILED")
    print(f"ERROR_TYPE={type(e).__name__}")
'

echo
echo "===== DIRECT INDEXER QUERY COMPLETE ====="
