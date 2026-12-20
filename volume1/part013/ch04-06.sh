# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 4: Confirming What Was Applied
# Section: 4.4 What Can Be Read
# Run on: security-core VM 220 (root)
# Script 6 of chapter 4 in this part

python3 - <<'PY'
import getpass
import ssl
import base64
import urllib.request
import urllib.error

password = getpass.getpass("ai-defense-reader password: ")
token = base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

ctx = ssl.create_default_context(
    cafile="/etc/wazuh-indexer/certs/root-ca.pem"
)
req = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-monitoring-2026.47w/_search?size=0",
    headers={"Authorization": "Basic " + token}
)

try:
    with urllib.request.urlopen(req, context=ctx, timeout=15) as response:
        print("MONITORING_ACCESS: HTTP", response.status)
        print("SCOPE_TEST_FAILED: unexpected access")
except urllib.error.HTTPError as e:
    print("MONITORING_ACCESS: HTTP", e.code)
    if e.code == 403:
        print("MONITORING_ACCESS_DENIED_OK")
    else:
        print("SCOPE_TEST_INCONCLUSIVE")
except Exception as e:
    print("TEST_ERROR:", type(e).__name__, str(e))

password = None
token = None
PY
