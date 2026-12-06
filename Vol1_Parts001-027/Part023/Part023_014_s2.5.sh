python3 - <<'PY'
import json
import ssl
import urllib.request

context = ssl.create_default_context(
    cafile="/etc/wazuh-indexer/certs/root-ca.pem"
)
context.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_plugins/_security/api/internalusers/ai-defense-reader"
request = urllib.request.Request(url)

with urllib.request.urlopen(request, context=context, timeout=10) as response:
    data = json.loads(response.read())
    user = data.get("ai-defense-reader", {})
    print("HTTP_STATUS:", response.status)
    print(json.dumps({
        "reserved": user.get("reserved"),
        "backend_roles": user.get("backend_roles", []),
        "attributes": user.get("attributes", {}),
        "description": user.get("description")
    }, indent=2))
PY
