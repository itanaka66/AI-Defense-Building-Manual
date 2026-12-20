# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 26 — Chapter 1: Where the Settings Are Read From
# Section: 1.1 Node Settings and the File
# Run on: security-core VM 220 (root)
# Script 1 of chapter 1 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_nodes/settings?flat_settings=true"
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=15) as res:
    data = json.load(res)

for node_id, node in data.get("nodes", {}).items():
    settings = node.get("settings", {})
    print("NODE:", node.get("name", node_id))
    for key in sorted(settings):
        if "audit" in key.lower():
            value = settings[key]
            if any(x in key.lower() for x in ("password", "token", "secret", "credential")):
                value = "[REDACTED]"
            print(f"{key} = {value}")
PY
