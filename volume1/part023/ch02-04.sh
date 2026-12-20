# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 2: Checking Roles and Users with the Administrator Certificate
# Section: 2.3 The Definition of ai_defense_alerts_read
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

python3 - <<'PY'
import json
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

url = "https://127.0.0.1:9200/_plugins/_security/api/roles/ai_defense_alerts_read"
request = urllib.request.Request(url)

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        data = json.loads(response.read())
        print("HTTP_STATUS:", response.status)
        print(json.dumps(data, indent=2))
except urllib.error.HTTPError as exc:
    print("HTTP_STATUS:", exc.code)
    print("ADMIN_ROLE_READ_FAILED")
except Exception as exc:
    print("CHECK_ERROR:", type(exc).__name__)
PY
