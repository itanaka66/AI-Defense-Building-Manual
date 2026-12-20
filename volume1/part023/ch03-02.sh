# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 23 — Chapter 3: Looking for Where the Audit Log Is Saved
# Section: 3.2 The Running Audit Configuration
# Run on: security-core VM 220 (root)
# Script 2 of chapter 3 in this part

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

url = "https://127.0.0.1:9200/_plugins/_security/api/audit"
request = urllib.request.Request(url)

try:
    with urllib.request.urlopen(request, context=context, timeout=10) as response:
        data = json.loads(response.read())
        print("HTTP_STATUS:", response.status)
        if isinstance(data, dict):
            for key, value in data.items():
                if key.lower() in ("audit", "config"):
                    print(key + ":")
                    print(json.dumps(value, indent=2))
                elif isinstance(value, (str, int, bool, type(None))):
                    print(f"{key}: {value}")
                else:
                    print(f"{key}: [structured configuration]")
        else:
            print("RESPONSE_TYPE:", type(data).__name__)
except urllib.error.HTTPError as exc:
    print("HTTP_STATUS:", exc.code)
    print("AUDIT_API_READ_FAILED")
except Exception as exc:
    print("CHECK_ERROR:", type(exc).__name__)
PY
