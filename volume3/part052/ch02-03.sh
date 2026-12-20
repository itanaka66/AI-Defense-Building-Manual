# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 2: Investigating the 502
# Section: 2.3 Searching Under the Same Conditions as the Relay
# Run on: VM 220
# Script 3 of chapter 2 in this part

echo "===== VM220: RELAY-IDENTICAL QUERY VALIDATION (ZERO DOCUMENTS) ====="

python3 - <<'PY'
import os
import ssl
import json
import base64
import subprocess
import urllib.request
import urllib.error
from pathlib import Path

pid = subprocess.check_output(
    ["systemctl", "show", "ai-defense-relay.service",
     "-p", "MainPID", "--value"], text=True
).strip()

env = Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
cred_dir = next(
    x.split(b"=", 1)[1].decode()
    for x in env if x.startswith(b"CREDENTIALS_DIRECTORY=")
)

password = (Path(cred_dir) / "indexer-password").read_bytes().strip()
auth = base64.b64encode(
    b"ai-defense-reader:" + password
).decode()

fields = [
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
]

query = {
    "size": 0,
    "track_total_hits": False,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": fields,
    "query": {
        "range": {
            "timestamp": {"gte": "now-15m"}
        }
    }
}

ctx = ssl.create_default_context(
    cafile=str(Path(cred_dir) / "indexer-ca")
)

req = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=json.dumps(query).encode(),
    headers={
        "Authorization": "Basic " + auth,
        "Content-Type": "application/json",
        "Accept": "application/json",
    },
    method="POST",
)

try:
    with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
        result = json.loads(r.read())
        print("HTTP_STATUS =", r.status)
        print("TIMED_OUT =", result.get("timed_out"))
        print("SHARDS =", result.get("_shards"))
        print("RESPONSE_KEYS =", sorted(result.keys()))
        print("HITS_CONTAINER_TYPE =", type(result.get("hits")).__name__)
        print("DOCUMENTS_RETURNED =", len(
            result.get("hits", {}).get("hits", [])
        ))
except urllib.error.HTTPError as e:
    print("HTTP_STATUS =", e.code)
    print("RESPONSE_BODY_DISPLAYED=NO")
except Exception as e:
    print("ERROR_TYPE =", type(e).__name__)

print("\nQUERY_SIZE=0")
print("ALERT_DOCUMENTS_RETURNED=NO")
print("PASSWORD_DISPLAYED=NO")
print("CONFIGURATION_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
