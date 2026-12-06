python3 - <<'PY'
import base64, json, ssl, urllib.request, urllib.error

password = open("/etc/credstore/ai-defense-indexer-password").read().strip()
auth = base64.b64encode(("ai-defense-reader:" + password).encode()).decode()
request = urllib.request.Request(
    "https://127.0.0.1:9200/_plugins/_security/api/roles/ai_defense_alerts_read",
    headers={"Authorization": "Basic " + auth},
)
context = ssl.create_default_context(cafile="/etc/credstore/ai-defense-indexer-ca")

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        data = json.loads(response.read())
        print("HTTP_STATUS:", response.status)
        print(json.dumps(data, indent=2))
except urllib.error.HTTPError as exc:
    print("HTTP_STATUS:", exc.code)
    print("ROLE_DEFINITION_NOT_READABLE_BY_THIS_ACCOUNT")
except Exception as exc:
    print("CHECK_ERROR:", type(exc).__name__)
PY
