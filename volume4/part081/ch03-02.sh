# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 3: Checking in Production
# Section: 3.2 Whether the Running Process Has the Recovery API
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. LIVE HEALTH ENDPOINT ====="
curl --silent --show-error --max-time 5 \
  -o /tmp/ai-defense-health-check.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health
cat /tmp/ai-defense-health-check.json
rm -f /tmp/ai-defense-health-check.json

echo
echo "===== 2. LIVE OPENAPI RECOVERY ROUTE ====="
venv/bin/python - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

try:
    with urllib.request.urlopen(url, timeout=5) as response:
        print(f"HTTP_STATUS={response.status}")
        spec = json.load(response)

    paths = spec.get("paths", {})
    target = "/api/v1/recovery/{execution_id}/resolve"

    if target in paths:
        print("RECOVERY_ROUTE=PRESENT")
        print("METHODS=" + ",".join(sorted(paths[target].keys())))
        operation = paths[target].get("post", {})
        print("OPERATION_ID=" + str(operation.get("operationId")))
        print("SECURITY_SCHEMES=" + json.dumps(
            spec.get("components", {}).get("securitySchemes", {}),
            ensure_ascii=True,
        ))
    else:
        print("RECOVERY_ROUTE=ABSENT")

    for path in (
        "/api/v1/approvals/{proposal_id}/approve",
        "/api/v1/approvals/{proposal_id}/reject",
    ):
        print(f"{path}={'PRESENT' if path in paths else 'ABSENT'}")

except Exception as exc:
    print(f"LIVE_API_CHECK_FAILED={type(exc).__name__}: {exc}")
    raise SystemExit(1)
PY

echo
echo "===== 3. SERVICE PROCESS STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
