# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 6: Preparing for the Relay API
# Section: 6.1 Alert Fields
# Run on: security-core VM 220 (root)
# Script 2 of chapter 6 in this part

python3 - <<'PY'
import json, urllib.request, urllib.error, base64
from pathlib import Path
from ssl import create_default_context

password = Path("/root/ai-defense-reader.password").read_text().strip()
auth = base64.b64encode(f"ai-defense-reader:{password}".encode()).decode()
body = json.dumps({
    "size": 1,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": [
        "timestamp", "rule.id", "rule.level", "rule.description",
        "agent.id", "agent.name", "agent.ip", "manager.name",
        "location", "decoder.name"
    ]
}).encode()
req = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=body,
    headers={"Authorization": f"Basic {auth}", "Content-Type": "application/json"}
)
ctx = create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
with urllib.request.urlopen(req, context=ctx, timeout=20) as r:
    result = json.load(r)

def walk(obj, prefix=""):
    for k, v in obj.items():
        path = f"{prefix}.{k}" if prefix else k
        if isinstance(v, dict):
            yield from walk(v, path)
        else:
            yield path, type(v).__name__

hits = result.get("hits", {}).get("hits", [])
print("SAMPLE_FOUND:", bool(hits))
if hits:
    for path, typ in sorted(walk(hits[0].get("_source", {}))):
        print(f"{path}: {typ}")
PY
