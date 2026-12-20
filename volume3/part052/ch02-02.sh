# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 2: Investigating the 502
# Section: 2.2 Indexer Search Permissions
# Run on: VM 220
# Script 2 of chapter 2 in this part

echo "===== VM220: READ-ONLY ALERT SEARCH PERMISSION TEST ====="

python3 - <<'PY'
import ssl
import json
import base64
import urllib.request
import urllib.error
from pathlib import Path

base = "https://127.0.0.1:9200"
ctx_admin = ssl.create_default_context(
    cafile="/etc/wazuh-indexer/certs/root-ca.pem"
)
ctx_admin.load_cert_chain(
    "/etc/wazuh-indexer/certs/admin.pem",
    "/etc/wazuh-indexer/certs/admin-key.pem"
)

# Refer to the Relay systemd credential. Do not display secrets.
import subprocess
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
reader_auth = base64.b64encode(
    b"ai-defense-reader:" + password
).decode()

body = json.dumps({
    "size": 0,
    "track_total_hits": False,
    "query": {"match_all": {}}
}).encode()

endpoint = base + "/wazuh-alerts-4.x-*/_search"

tests = [
    ("ADMIN_CERT", ctx_admin, {}),
    ("READER_USER", ssl.create_default_context(
        cafile=str(Path(cred_dir) / "indexer-ca")
    ), {"Authorization": "Basic " + reader_auth}),
]

for name, ctx, headers in tests:
    print("\n---", name, "---")
    req = urllib.request.Request(
        endpoint,
        data=body,
        headers={
            "Content-Type": "application/json",
            "Accept": "application/json",
            **headers
        },
        method="POST"
    )
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
            result = json.loads(r.read())
            print("HTTP_STATUS =", r.status)
            print("TIMED_OUT =", result.get("timed_out"))
            print("SHARDS =", result.get("_shards"))
            print("TOTAL_HITS =", result.get("hits", {}).get("total"))
    except urllib.error.HTTPError as e:
        print("HTTP_STATUS =", e.code)
        print("RESPONSE_BODY_DISPLAYED=NO")
    except Exception as e:
        print("ERROR_TYPE =", type(e).__name__)

print("\nSEARCH_SIZE=0")
print("ALERT_DOCUMENTS_RETURNED=NO")
print("PASSWORD_DISPLAYED=NO")
print("CONFIGURATION_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
