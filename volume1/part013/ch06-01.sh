# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 6: Preparing for the Relay API
# Section: 6.1 Alert Fields
# Run on: security-core VM 220 (root)
# Script 1 of chapter 6 in this part

python3 - <<'PY'
import json, urllib.request, base64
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
        "location", "decoder.name", "data.srcip", "data.dstip",
        "data.srcport", "data.dstport", "data.protocol", "data.action"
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
source = result["hits"]["hits"][0].get("_source", {}) if result["hits"]["hits"] else {}
def paths(obj, prefix=""):
    out = []
    for k, v in obj.items():
        p = f"{prefix}.{k}" if prefix else k
        out.append(p)
        if isinstance(v, dict):
            out.extend(paths(v, p))
    return out
print("MATCH_COUNT:", result["hits"]["total"]["value"] if isinstance(result["hits"]["total"], dict) else result["hits"]["total"])
print("RETURNED_FIELD_PATHS:")
for field in paths(source):
    print(field)
PY
