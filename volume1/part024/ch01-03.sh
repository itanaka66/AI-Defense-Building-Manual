# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 1: Checking Through the API
# Section: 1.2 The Audit Settings
# Run on: security-core VM 220 (root)
# Script 3 of chapter 1 in this part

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
    config = data.get("config", {})
    print("HTTP_STATUS:", res.status)
    print("CONFIG_TYPE:", type(config).__name__)
    if isinstance(config, dict):
        for key, value in config.items():
            if isinstance(value, dict):
                print(f"{key}:")
                for subkey, subvalue in value.items():
                    if any(word in subkey.lower() for word in ("index", "type", "enabled", "log", "audit")):
                        print(f"  {subkey}: {json.dumps(subvalue, ensure_ascii=False)}")
            elif any(word in key.lower() for word in ("index", "type", "enabled", "log", "audit")):
                print(f"{key}: {json.dumps(value, ensure_ascii=False)}")
    else:
        print("CONFIG_VALUE_TYPE:", type(config).__name__)
PY
