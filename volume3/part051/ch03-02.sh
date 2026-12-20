# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 51 — Chapter 3: Testing with /health
# Section: 3.2 Testing TLS and Bearer Authentication
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== VM230 -> VM220: TLS + BEARER AUTH HEALTH TEST ====="

cd /opt/ai-defense-manager || true

venv/bin/python - <<'PY'
from pathlib import Path
import httpx
import sys

base_url = "https://192.168.0.220:8765"
ca_file = Path("/etc/ai-defense-manager/credentials/relay-ca.crt")
token_file = Path("/etc/ai-defense-manager/credentials/relay-api.token")

print("CA_FILE_EXISTS =", ca_file.is_file())
print("TOKEN_FILE_EXISTS =", token_file.is_file())

if not ca_file.is_file() or not token_file.is_file():
    print("RESULT=PRECHECK_FAILED")
    sys.exit(0)

token = token_file.read_text(encoding="utf-8").strip()

if not token:
    print("RESULT=EMPTY_TOKEN")
    sys.exit(0)

try:
    with httpx.Client(
        verify=str(ca_file),
        timeout=10.0,
        follow_redirects=False,
    ) as client:
        response = client.get(
            base_url + "/health",
            headers={"Authorization": "Bearer " + token},
        )

    print("HTTP_STATUS =", response.status_code)
    print("RESPONSE_BODY =", response.text[:512])

    if response.status_code == 200 and response.json() == {"status": "ok"}:
        print("TLS_VERIFICATION=PASS")
        print("BEARER_AUTHENTICATION=PASS")
        print("RELAY_HEALTH=PASS")
        print("RESULT=PASS")
    else:
        print("RESULT=FAIL")

except httpx.ConnectError as exc:
    print("CONNECTION_OR_TLS_ERROR =", type(exc).__name__)
    print("RESULT=FAIL")
except httpx.TimeoutException:
    print("ERROR=TIMEOUT")
    print("RESULT=FAIL")
except Exception as exc:
    print("ERROR_TYPE =", type(exc).__name__)
    print("RESULT=FAIL")

print("TOKEN_DISPLAYED=NO")
print("WAZUH_INDEXER_REQUEST=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_REQUEST=NO")
PY
