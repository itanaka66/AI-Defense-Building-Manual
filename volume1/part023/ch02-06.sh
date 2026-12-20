# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 2: Checking Roles and Users with the Administrator Certificate
# Section: 2.4 The Definition of own_index
# Run on: security-core VM 220 (root)
# Script 6 of chapter 2 in this part

python3 - <<'PY'
import ssl
import urllib.request
import urllib.error

context = ssl.create_default_context(
    cafile="/etc/wazuh-indexer/certs/root-ca.pem"
)
context.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/ai-defense-reader"
request = urllib.request.Request(url, method="HEAD")

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        print("INDEX_EXISTS: yes")
        print("HTTP_STATUS:", response.status)
except urllib.error.HTTPError as exc:
    if exc.code == 404:
        print("INDEX_EXISTS: no")
        print("HTTP_STATUS:", exc.code)
    else:
        print("HTTP_STATUS:", exc.code)
except Exception as exc:
    print("CHECK_ERROR:", type(exc).__name__)
PY
