python3 - <<'PY'
import json
import ssl
import urllib.request

base = "/etc/ai-defense-manager/credentials"
with open(base + "/relay-api.token", "r") as f:
    token = f.read().strip()

ctx = ssl.create_default_context(cafile=base + "/relay-ca.crt")
req = urllib.request.Request(
    "https://192.168.0.220:8765/health",
    headers={"Authorization": "Bearer " + token},
    method="GET",
)
try:
    with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
        print("HTTP_STATUS:", r.status)
        print("RESPONSE:", json.dumps(json.loads(r.read()), ensure_ascii=False))
except Exception as e:
    print("HEALTH_TEST_FAILED:", type(e).__name__, str(e))
    raise
PY
