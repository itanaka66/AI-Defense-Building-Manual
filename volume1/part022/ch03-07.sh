# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 22 — Chapter 3: The Indexer's Read-Only User
# Section: 3.2 Authentication on the Running Indexer
# Run on: VM 220
# Script 7 of chapter 3 in this part

python3 - <<'PY'
import base64, json, ssl, urllib.request, urllib.error

password = open(
    "/etc/credstore/ai-defense-indexer-password", "r"
).read().strip()

token = base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

request = urllib.request.Request(
    "https://127.0.0.1:9200/_plugins/_security/authinfo",
    headers={"Authorization": "Basic " + token},
)

context = ssl.create_default_context(
    cafile="/etc/credstore/ai-defense-indexer-ca"
)

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        data = json.loads(response.read())
        print("HTTP_STATUS:", response.status)
        for key in ("user_name", "backend_roles", "roles", "is_admin"):
            if key in data:
                print(f"{key}: {data[key]}")
except urllib.error.HTTPError as exc:
    print("HTTP_STATUS:", exc.code)
    print("AUTHENTICATION_OR_AUTHORIZATION_FAILED")
except Exception as exc:
    print("CHECK_ERROR:", type(exc).__name__)
PY
