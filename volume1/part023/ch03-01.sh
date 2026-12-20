# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.1 Indices
# Run on: security-core VM 220 (root)
# Script 1 of chapter 3 in this part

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

url = "https://127.0.0.1:9200/_cat/indices?format=json&h=index"
request = urllib.request.Request(url)

with urllib.request.urlopen(request, context=context, timeout=10) as response:
    indices = json.loads(response.read())
    print("HTTP_STATUS:", response.status)
    for item in indices:
        name = item.get("index", "")
        if "audit" in name.lower() or "security" in name.lower():
            print(name)
PY
