# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 2: Examining the API and How History Is Saved
# Section: 2.1 The API and the Shape of the Response
# Run on: VM 230
# Script 3 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: API TEST SAFETY DISCOVERY ====="

echo
echo "--- 1. Application initialization and lifespan ---"
sed -n '1,180p' "$ROOT/app/main.py"

echo
echo "--- 2. API authentication dependency ---"
sed -n '1,260p' "$ROOT/app/core/api_auth.py"

echo
echo "--- 3. Analysis history function signature and implementation ---"
sed -n '1,190p' "$ROOT/app/services/analysis_history.py"

echo
echo "--- 4. Existing test conventions ---"
sed -n '1,240p' "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "--- 5. Test dependencies in requirements lock ---"
cat "$ROOT/requirements.lock"

echo
echo "--- 6. API router imports and dependency side effects ---"
grep -R -n -E 'lifespan|startup|on_event|create_engine|sqlite3.connect|httpx.AsyncClient' \
  "$ROOT/app/main.py" "$ROOT/app/core" "$ROOT/app/api" \
  --include='*.py' | head -180

echo
echo "API_TEST_SAFETY_DISCOVERY_COMPLETE"
