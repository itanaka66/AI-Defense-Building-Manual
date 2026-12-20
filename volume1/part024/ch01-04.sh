# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 1: Checking Through the API
# Section: 1.3 All Indices
# Run on: security-core VM 220 (root)
# Script 4 of chapter 1 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_cat/indices?format=json&h=index,docs.count,store.size&s=index"
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    indices = json.loads(res.read())
    print("HTTP_STATUS:", res.status)
    print("TOTAL_INDICES:", len(indices))
    for item in indices:
        name = item.get("index", "")
        if name.startswith(".") or any(
            word in name.lower()
            for word in ("audit", "security", "compliance", "log")
        ):
            print(json.dumps(item, ensure_ascii=False))
PY
