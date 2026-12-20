# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 4: Confirming What Was Applied
# Section: 4.3 Authenticating the User
# Run on: security-core VM 220 (root)
# Script 3 of chapter 4 in this part

python3 - <<'PY'
import getpass
import json
import urllib.request
import urllib.error
import ssl
import base64

password = getpass.getpass("ai-defense-reader password: ")
context = ssl.create_default_context(
    cafile="/etc/wazuh-indexer/certs/root-ca.pem"
)
url = "https://127.0.0.1:9200/_plugins/_security/authinfo"
token = base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()
request = urllib.request.Request(
    url, headers={"Authorization": "Basic " + token}
)

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        data = json.loads(response.read())
        print("HTTP_STATUS:", response.status)
        print("USER:", data.get("user_name"))
        print("BACKEND_ROLES:", data.get("backend_roles"))
        print("ROLES:", data.get("roles"))
        print("AUTHENTICATION_TEST_OK")
except urllib.error.HTTPError as e:
    print("HTTP_STATUS:", e.code)
    print("AUTHENTICATION_TEST_FAILED")
except Exception as e:
    print("CONNECTION_TEST_FAILED:", type(e).__name__, str(e))
finally:
    password = None
    token = None
PY
