# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.4 Checking with the New Password
# Run on: security-core VM 220 (root)
# Script 15 of chapter 5 in this part

python3 - <<'PY'
import json, urllib.request, urllib.error, base64
from pathlib import Path
from ssl import create_default_context

password = Path("/root/ai-defense-reader.password").read_text().strip()
auth = base64.b64encode(f"ai-defense-reader:{password}".encode()).decode()
ctx = create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")

for index, label in [
    ("wazuh-alerts-4.x-*/_search?size=0", "ALERTS"),
    ("wazuh-monitoring-*/_search?size=0", "MONITORING"),
]:
    req = urllib.request.Request(
        f"https://127.0.0.1:9200/{index}",
        headers={"Authorization": f"Basic {auth}"}
    )
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
            print(label, "HTTP", r.status)
    except urllib.error.HTTPError as e:
        print(label, "HTTP", e.code)
PY
