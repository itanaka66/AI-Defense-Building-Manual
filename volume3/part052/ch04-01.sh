# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 4: Fetching Alerts Again
# Section: 4.1 /health
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== VM230: POST-RESTART RELAY HEALTH CHECK ====="

python3 - <<'PY'
import json
import ssl
import urllib.request
from pathlib import Path

base = "https://192.168.0.220:8765"
credentials = Path("/etc/ai-defense-manager/credentials")
ca_file = credentials / "relay-ca.crt"
token_file = credentials / "relay-api.token"

if not ca_file.is_file() or not token_file.is_file():
    raise RuntimeError("Required credential file is unavailable")

token = token_file.read_text(encoding="utf-8").strip()
if not token:
    raise RuntimeError("Relay token is empty")

context = ssl.create_default_context(cafile=str(ca_file))
request = urllib.request.Request(
    base + "/health",
    headers={"Authorization": "Bearer " + token},
    method="GET",
)

try:
    with urllib.request.urlopen(
        request, context=context, timeout=10
    ) as response:
        body = response.read(4096)
        print("HTTP_STATUS =", response.status)
        print("TLS_VERIFICATION = PASS")
        print("BEARER_AUTH = PASS")
        try:
            print("BODY =", json.dumps(
                json.loads(body.decode("utf-8")),
                ensure_ascii=False
            ))
        except Exception:
            print("BODY_JSON = INVALID")
except Exception as exc:
    print("HEALTH_CHECK = FAILED")
    print("ERROR_TYPE =", type(exc).__name__)
    if hasattr(exc, "code"):
        print("HTTP_STATUS =", exc.code)

print("ALERTS_ENDPOINT_REQUESTED = NO")
print("INDEXER_SEARCH_REQUESTED = NO")
print("DATABASE_REQUESTED = NO")
print("OLLAMA_REQUESTED = NO")
PY
