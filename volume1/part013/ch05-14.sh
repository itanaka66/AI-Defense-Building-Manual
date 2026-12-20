# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.4 Checking with the New Password
# Run on: security-core VM 220 (root)
# Script 14 of chapter 5 in this part

python3 - <<'PY'
import json
import urllib.request
import urllib.error
import base64
from pathlib import Path
from ssl import create_default_context

password = Path("/root/ai-defense-reader.password").read_text().strip()
token = base64.b64encode(f"ai-defense-reader:{password}".encode()).decode()
req = urllib.request.Request(
    "https://127.0.0.1:9200/_plugins/_security/authinfo",
    headers={"Authorization": f"Basic {token}"}
)
ctx = create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
try:
    with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
        data = json.load(r)
        print("HTTP_STATUS:", r.status)
        print("USER:", data.get("user_name"))
        print("ROLE_PRESENT:", "ai_defense_alerts_read" in data.get("roles", []))
        print("AUTHENTICATION_TEST_OK")
except urllib.error.HTTPError as e:
    print("HTTP_STATUS:", e.code)
    print("AUTHENTICATION_TEST_FAILED")
PY
