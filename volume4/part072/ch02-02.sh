# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 2: Examining the API and How History Is Saved
# Section: 2.1 The API and the Shape of the Response
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: API TEST AND SCHEMA DISCOVERY ====="

echo
echo "--- 1. API-related test files ---"
find "$ROOT/tests" -maxdepth 2 -type f \
  \( -iname '*api*' -o -iname '*analysis*' -o -iname '*wazuh*' \) \
  -printf '%p\n' | sort

echo
echo "--- 2. References to analysis API routes and handlers in tests ---"
grep -R -n -E '/api/v1/analysis|/api/v1/wazuh/analyze|create_analysis|analyze_wazuh_events|TestClient|ASGITransport' \
  "$ROOT/tests" --include='*.py' || true

echo
echo "--- 3. Analysis proposal schema ---"
sed -n '1,260p' "$ROOT/app/schemas/analysis_proposal.py"

echo
echo "--- 4. Action proposal schema ---"
sed -n '1,280p' "$ROOT/app/schemas/action.py"

echo
echo "--- 5. Defense policy decision definitions ---"
sed -n '1,300p' "$ROOT/app/agents/defense_policy.py"

echo
echo "--- 6. Correlation result definitions ---"
sed -n '1,260p' "$ROOT/app/agents/incident_correlation.py"

echo
echo "--- 7. Installed test and web framework versions ---"
"$ROOT/venv/bin/python" - <<'PY'
from importlib.metadata import PackageNotFoundError, version

for package in ("fastapi", "httpx", "pydantic", "starlette"):
    try:
        print(f"{package}={version(package)}")
    except PackageNotFoundError:
        print(f"{package}=NOT_INSTALLED")
PY

echo
echo "API_TEST_AND_SCHEMA_DISCOVERY_COMPLETE"
