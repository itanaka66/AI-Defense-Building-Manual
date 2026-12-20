# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 1: Checking Through the API
# Section: 1.4 Every Item of the Audit Settings
# Run on: security-core VM 220 (root)
# Script 6 of chapter 1 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

req = urllib.request.Request(
    "https://127.0.0.1:9200/_plugins/_security/api/audit"
)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    data = json.loads(res.read())
    print("HTTP_STATUS:", res.status)

    def show_keys(obj, prefix=""):
        if isinstance(obj, dict):
            for key, value in obj.items():
                path = f"{prefix}.{key}" if prefix else key
                if isinstance(value, dict):
                    print(path + ":")
                    show_keys(value, path)
                else:
                    print(path, "=", json.dumps(value, ensure_ascii=False))
        else:
            print("CONFIG_TYPE:", type(obj).__name__)

    show_keys(data.get("config", {}))
PY
