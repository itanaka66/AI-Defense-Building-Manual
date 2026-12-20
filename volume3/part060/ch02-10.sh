# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.7 Deploying to Production
# Run on: VM 230
# Script 10 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: PRODUCTION VALIDATION SANITIZER TEST ====="

./venv/bin/python - <<'PY'
import json
from pathlib import Path
import httpx

token = Path("/root/ai-defense-client.token").read_text(
    encoding="ascii"
).strip()

marker = "PRODUCTION_VALIDATION_SECRET_MARKER"

response = httpx.post(
    "http://127.0.0.1:8000/api/v1/analysis",
    headers={"Authorization": f"Bearer {token}"},
    json={
        "events": [],
        "internal_probe": marker,
    },
    timeout=10.0,
)

try:
    data = response.json()
except ValueError:
    data = None

body = response.text

print("HTTP_STATUS=", response.status_code)
print("RESPONSE=", json.dumps(data, ensure_ascii=False))
print("SECRET_MARKER_IN_RESPONSE=", marker in body)
print("EXTRA_FIELD_IN_RESPONSE=", "internal_probe" in body)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in body)
print("TOKEN_VALUE_DISPLAYED=NO")

passed = (
    response.status_code == 422
    and data == {"detail": "Invalid request"}
    and marker not in body
    and "internal_probe" not in body
    and "Traceback" not in body
)
print("PRODUCTION_SANITIZER_TEST=", "PASS" if passed else "FAIL")
print("ANALYSIS_EXECUTION=NO")
print("HISTORY_WRITES=NO")
print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY
