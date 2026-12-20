# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 25 — Chapter 3: What Is Recorded
# Section: 3.4 The Scope of Document Read/Write Auditing (Compliance)
# Run on: security-core VM 220 (root)
# Script 14 of chapter 3 in this part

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
    "https://127.0.0.1:9200/_plugins/_security/api/audit",
    headers={"Accept": "application/json"}
)

with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
    data = json.load(r)

compliance = data["config"]["compliance"]
for key in (
    "enabled",
    "write_watched_indices",
    "read_watched_fields",
    "read_ignore_users",
    "write_ignore_users",
    "read_metadata_only",
    "write_metadata_only",
    "write_log_diffs",
):
    print(f"{key}: {compliance.get(key)}")
PY
