# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 1: Checking Through the API
# Section: 1.2 The Audit Settings
# Run on: security-core VM 220 (root)
# Script 2 of chapter 1 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_plugins/_security/api/audit"
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=10) as res:
    data = json.loads(res.read())
    audit = data.get("audit", {})
    print("HTTP_STATUS:", res.status)
    for key in (
        "enabled",
        "enable_rest",
        "enable_transport",
        "log_request_body",
        "resolve_indices",
        "disabled_rest_categories",
        "disabled_transport_categories",
    ):
        if key in audit:
            print(f"{key}: {json.dumps(audit[key], ensure_ascii=False)}")
    print("OTHER_TOP_LEVEL_KEYS:", sorted(k for k in data if k not in ("audit", "_readonly")))
PY
