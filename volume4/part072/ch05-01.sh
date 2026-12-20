# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 5: Integration Tests over HTTP
# Section: 5.1 Authentication and the Test Environment
# Run on: VM 230
# Script 1 of chapter 5 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== API AUTH IMPLEMENTATION ====="
nl -ba app/core/api_auth.py | sed -n '1,260p'

echo "===== API TOKEN SERVICE ====="
nl -ba app/services/api_tokens.py | sed -n '1,260p'

echo "===== CURRENT API TESTS ====="
nl -ba tests/test_security_analysis_api.py | sed -n '1,300p'

echo "===== REQUEST AND RESPONSE SCHEMAS ====="
nl -ba app/schemas/analysis.py | sed -n '1,220p'
nl -ba app/schemas/security_event.py | sed -n '1,240p'
nl -ba app/schemas/wazuh.py | sed -n '1,180p'
nl -ba app/schemas/security_analysis_response.py | sed -n '1,220p'

echo "===== HTTP TEST CLIENT AVAILABILITY ====="
"$ROOT/venv/bin/python" - <<'PY'
from importlib.metadata import PackageNotFoundError, version

for package in ("fastapi", "starlette", "httpx", "anyio"):
    try:
        print(f"{package}={version(package)}")
    except PackageNotFoundError:
        print(f"{package}=NOT_INSTALLED")

try:
    from fastapi.testclient import TestClient
    print("FASTAPI_TESTCLIENT=AVAILABLE")
except Exception as exc:
    print(f"FASTAPI_TESTCLIENT=UNAVAILABLE:{type(exc).__name__}")
PY

echo "HTTP_INTEGRATION_TEST_DISCOVERY_COMPLETE"
