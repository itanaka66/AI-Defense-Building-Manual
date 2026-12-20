# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.4 Searching Alerts
# Run on: VM 220
# Script 9 of chapter 3 in this part

python3 - <<'PY'
import base64, json, ssl, urllib.request, urllib.error

password = open("/etc/credstore/ai-defense-indexer-password").read().strip()
auth = base64.b64encode(("ai-defense-reader:" + password).encode()).decode()

query = {
    "size": 1,
    "track_total_hits": False,
    "_source": False,
    "query": {
        "range": {
            "timestamp": {"gte": "now-15m"}
        }
    }
}

request = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=json.dumps(query).encode(),
    headers={
        "Authorization": "Basic " + auth,
        "Content-Type": "application/json",
    },
    method="POST",
)

context = ssl.create_default_context(
    cafile="/etc/credstore/ai-defense-indexer-ca"
)

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        data = json.loads(response.read())
        hits = data.get("hits", {}).get("hits", [])
        print("HTTP_STATUS:", response.status)
        print("SEARCH_API_ACCESS: OK")
        print("RETURNED_HITS:", len(hits))
except urllib.error.HTTPError as exc:
    print("HTTP_STATUS:", exc.code)
    print("SEARCH_API_ACCESS: DENIED")
except Exception as exc:
    print("CHECK_ERROR:", type(exc).__name__)
PY
