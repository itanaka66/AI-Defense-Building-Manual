# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.5 Test Environment
# Run on: VM 230
# Script 10 of chapter 1 in this part

echo "===== VM230: AGENT IMPLEMENTATION TEST ENVIRONMENT ====="

ROOT=/opt/ai-defense-manager

echo
echo "--- 1. Python runtime ---"
"$ROOT/venv/bin/python" --version

echo
echo "--- 2. Test framework availability ---"
"$ROOT/venv/bin/python" - <<'PY'
from importlib.util import find_spec

for name in ("pytest", "pytest_asyncio", "httpx", "pydantic", "fastapi"):
    print(f"{name}: {'AVAILABLE' if find_spec(name) else 'NOT_INSTALLED'}")
PY

echo
echo "--- 3. Locked dependency names and versions ---"
sed -E 's/([A-Za-z0-9_.-]+)==([^ ;]+).*/\1==\2/; t; d' \
  "$ROOT/requirements.lock"

echo
echo "--- 4. Agent and policy directory metadata ---"
stat -c '%n | owner=%U:%G | mode=%a' \
  "$ROOT/app/agents" "$ROOT/app/policies" "$ROOT/tests"

echo
echo "FILES_MODIFIED=NO"
echo "DATABASE_CONTENT_READ=NO"
echo "SERVICE_RESTARTED=NO"
