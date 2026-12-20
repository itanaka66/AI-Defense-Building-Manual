# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 3: Is It Set Through Another Path?
# Section: 3.3 Cluster Settings
# Run on: security-core VM 220 (root)
# Script 4 of chapter 3 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

url = "https://127.0.0.1:9200/_cluster/settings?include_defaults=true&flat_settings=true"
req = urllib.request.Request(url)

with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
    data = json.loads(r.read())

for section in ("persistent", "transient", "defaults"):
    settings = data.get(section, {})
    matches = {
        k: ("[VALUE HIDDEN]" if any(x in k.lower() for x in ("password", "token", "secret")) else v)
        for k, v in settings.items()
        if "plugins.security.audit" in k.lower()
    }
    print(section.upper(), json.dumps(matches, ensure_ascii=False))
PY
