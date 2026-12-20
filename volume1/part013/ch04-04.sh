# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 4: Confirming What Was Applied
# Section: 4.4 What Can Be Read
# Run on: security-core VM 220 (root)
# Script 4 of chapter 4 in this part

python3 - <<'PY'
import getpass
import ssl
import json
import base64
import urllib.request
import urllib.error

password = getpass.getpass("ai-defense-reader password: ")
ctx = ssl.create_default_context(
    cafile="/etc/wazuh-indexer/certs/root-ca.pem"
)
token = base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

tests = [
    ("ALERTS_READ", "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search?size=0"),
    ("ARCHIVES_DENIED", "https://127.0.0.1:9200/wazuh-archives-4.x-*/_search?size=0"),
]

for name, url in tests:
    req = urllib.request.Request(
        url,
        headers={"Authorization": "Basic " + token}
    )
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=15) as response:
            print(name, "HTTP", response.status)
            if name == "ARCHIVES_DENIED":
                print("SCOPE_TEST_FAILED: archives unexpectedly accessible")
            else:
                print("ALERTS_READ_ALLOWED")
    except urllib.error.HTTPError as e:
        print(name, "HTTP", e.code)
        if name == "ARCHIVES_DENIED" and e.code == 403:
            print("ARCHIVES_ACCESS_DENIED_OK")
        elif name == "ALERTS_READ":
            print("ALERTS_READ_FAILED")
    except Exception as e:
        print(name, "ERROR", type(e).__name__, str(e))

password = None
token = None
PY
