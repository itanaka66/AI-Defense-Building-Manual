# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.5 Fields Returned
# Run on: VM 220
# Script 10 of chapter 3 in this part

python3 - <<'PY'
import base64, json, ssl, urllib.request

password = open("/etc/credstore/ai-defense-indexer-password").read().strip()
auth = base64.b64encode(("ai-defense-reader:" + password).encode()).decode()

fields = [
    "timestamp", "agent.id", "agent.ip", "agent.name",
    "manager.name", "rule.level", "rule.description",
    "rule.id", "location", "decoder.name"
]

query = {
    "size": 1,
    "track_total_hits": False,
    "_source": fields,
    "query": {"range": {"timestamp": {"gte": "now-15m"}}}
}

request = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=json.dumps(query).encode(),
    headers={"Authorization": "Basic " + auth, "Content-Type": "application/json"},
    method="POST"
)

context = ssl.create_default_context(
    cafile="/etc/credstore/ai-defense-indexer-ca"
)

with urllib.request.urlopen(request, context=context, timeout=10) as response:
    data = json.loads(response.read())
    hits = data.get("hits", {}).get("hits", [])
    print("HTTP_STATUS:", response.status)
    print("RETURNED_HITS:", len(hits))
    if hits:
        source = hits[0].get("_source", {})
        print("RETURNED_FIELDS:", sorted(source.keys()))
        forbidden = {"full_log", "data", "command", "pwd", "user"}
        print("FORBIDDEN_FIELDS_PRESENT:", sorted(forbidden.intersection(source)))
PY
