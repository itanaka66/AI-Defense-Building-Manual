# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 2: Checking Roles and Users with the Administrator Certificate
# Section: 2.1 ai-defense-reader Cannot View the List
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

python3 - <<'PY'
import base64, json, ssl, urllib.request, urllib.error

password = open("/etc/credstore/ai-defense-indexer-password").read().strip()
auth = base64.b64encode(("ai-defense-reader:" + password).encode()).decode()

request = urllib.request.Request(
    "https://127.0.0.1:9200/_cat/indices?format=json&h=index",
    headers={"Authorization": "Basic " + auth},
)

context = ssl.create_default_context(
    cafile="/etc/credstore/ai-defense-indexer-ca"
)

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        indices = json.loads(response.read())
        names = sorted(
            item.get("index", "")
            for item in indices
            if any(word in item.get("index", "").lower()
                   for word in ("audit", "security", "compliance"))
        )
        print("HTTP_STATUS:", response.status)
        print("MATCHING_INDEX_COUNT:", len(names))
        for name in names:
            print(name)
except urllib.error.HTTPError as exc:
    print("HTTP_STATUS:", exc.code)
    print("INDEX_LIST_ACCESS_DENIED")
except Exception as exc:
    print("CHECK_ERROR:", type(exc).__name__)
PY
