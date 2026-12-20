# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 2: Finding Where the Source IP Is Dropped
# Section: 2.3 Whether the Indexer Has the Fields
# Run on: VM 220
# Script 4 of chapter 2 in this part

set -euo pipefail

UNIT="ai-defense-indexer-field-check-$(date +%s)"

systemd-run \
  --quiet \
  --wait \
  --pipe \
  --collect \
  --unit="$UNIT" \
  --uid=ai-defense-relay \
  --property="LoadCredential=indexer-password:/etc/credstore/ai-defense-indexer-password" \
  --property="LoadCredential=indexer-ca:/etc/credstore/ai-defense-indexer-ca" \
  /opt/ai-defense-relay/venv/bin/python -c '
import os
import json
import ssl
import base64
import urllib.request
from pathlib import Path

directory = Path(os.environ["CREDENTIALS_DIRECTORY"])
password = (directory / "indexer-password").read_bytes().strip().decode()
ca = directory / "indexer-ca"

auth = base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

context = ssl.create_default_context(cafile=str(ca))
endpoint = "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search"

fields = ("agent.name", "data.srcip", "data.dstip")

print("===== INDEXER FIELD EXISTENCE CHECK: LAST 7 DAYS =====")

for field in fields:
    body = {
        "size": 1,
        "track_total_hits": False,
        "_source": [field],
        "query": {
            "bool": {
                "filter": [
                    {"range": {"timestamp": {"gte": "now-7d"}}},
                    {"exists": {"field": field}}
                ]
            }
        }
    }

    request = urllib.request.Request(
        endpoint,
        data=json.dumps(body).encode(),
        headers={
            "Authorization": "Basic " + auth,
            "Content-Type": "application/json",
            "Accept": "application/json"
        },
        method="POST"
    )

    try:
        with urllib.request.urlopen(
            request, context=context, timeout=10
        ) as response:
            result = json.loads(response.read(1024 * 1024))

        hits = result.get("hits", {}).get("hits", [])
        status = "PRESENT" if hits else "NOT_FOUND_IN_7D"
        print(field + ": " + status)

    except Exception as exc:
        print(field + ": QUERY_FAILED (" + type(exc).__name__ + ")")
        raise SystemExit(1)

print("===== FIELD CHECK COMPLETE =====")
'
