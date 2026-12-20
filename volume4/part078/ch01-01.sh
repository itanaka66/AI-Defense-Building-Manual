# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 1: Checking the Approval API Routes
# Section: 1.1 The Running Process
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. SYSTEMD UNIT (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ExecStart -p ActiveState -p SubState -p NRestarts

echo
echo "===== 2. RUNNING PROCESS DETAILS ====="
PID=$(systemctl show ai-defense-manager.service -p MainPID --value)
if [ "$PID" -gt 0 ] 2>/dev/null && [ -d "/proc/$PID" ]; then
  ps -p "$PID" -o pid=,ppid=,user=,lstart=,comm=
  printf 'CMDLINE='
  tr '\0' ' ' < "/proc/$PID/cmdline"
  printf '\n'
  printf 'CWD='
  readlink "/proc/$PID/cwd"
else
  echo "MAIN_PROCESS_NOT_FOUND"
fi

echo
echo "===== 3. APPROVAL SOURCE METADATA ====="
stat -c '%n | mtime=%y | size=%s' \
  app/api/approvals.py \
  app/services/action_approval.py \
  app/services/analysis_history.py

echo
echo "===== 4. LIVE OPENAPI ROUTE CHECK ====="
./venv/bin/python - <<'PY'
import json
import urllib.error
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"
try:
    with urllib.request.urlopen(url, timeout=5) as response:
        spec = json.load(response)
    paths = spec.get("paths", {})
    approval_paths = {
        path: sorted(method.upper() for method in methods)
        for path, methods in paths.items()
        if path.startswith("/api/v1/approvals")
    }
    print("OPENAPI_HTTP=200")
    if approval_paths:
        for path, methods in sorted(approval_paths.items()):
            print(f"ROUTE={path} METHODS={','.join(methods)}")
    else:
        print("APPROVAL_ROUTES=NOT_EXPOSED")
except urllib.error.HTTPError as exc:
    print(f"OPENAPI_HTTP={exc.code}")
except Exception as exc:
    print(f"OPENAPI_CHECK_ERROR={type(exc).__name__}")
PY

echo
echo "===== 5. LIVE APPROVAL REQUEST SCHEMA ====="
./venv/bin/python - <<'PY'
import json
import urllib.request

try:
    with urllib.request.urlopen(
        "http://127.0.0.1:8000/openapi.json", timeout=5
    ) as response:
        spec = json.load(response)

    for path in (
        "/api/v1/approvals/{proposal_id}/approve",
        "/api/v1/approvals/{proposal_id}/reject",
    ):
        operation = spec.get("paths", {}).get(path, {}).get("post")
        if not operation:
            print(f"{path}: NOT_REGISTERED")
            continue
        body = operation.get("requestBody", {})
        content = body.get("content", {})
        schema = content.get("application/json", {}).get("schema")
        print(f"{path}: REQUEST_BODY={'YES' if schema else 'NO'}")
        if schema:
            print("REQUEST_SCHEMA=" + json.dumps(schema, ensure_ascii=True))
except Exception as exc:
    print(f"SCHEMA_CHECK_ERROR={type(exc).__name__}")
PY
