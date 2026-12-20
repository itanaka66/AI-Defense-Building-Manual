# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 4: Routing the API Through the Orchestration Agent (Stage 2)
# Section: 4.3 Fixing the Test's Expected Value
# Run on: VM 230
# Script 2 of chapter 4 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== VERIFY EXECUTION IDENTITY ====="
id

echo "===== FIX: TUPLE EXPECTATION ====="
python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_security_analysis_api.py")
source = path.read_text()
old = """        self.assertEqual(
            response.correlation.uncorrelated_event_ids,
            [event.event_id],
        )
"""
new = """        self.assertEqual(
            response.correlation.uncorrelated_event_ids,
            (event.event_id,),
        )
"""
if old not in source:
    raise SystemExit("Expected assertion not found; no change made")
path.write_text(source.replace(old, new, 1))
print("TEST_EXPECTATION_UPDATED")
PY

echo "===== API TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api -v

echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo "===== ROUTER RESPONSE MODEL CHECK ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
from app.main import app

expected = {"/api/v1/analysis", "/api/v1/wazuh/analyze"}
found = set()

for route in app.routes:
    path = getattr(route, "path", None)
    if path in expected:
        found.add(path)
        print(path, sorted(route.methods), route.response_model.__name__)

if found != expected:
    raise SystemExit(f"Missing routes: {sorted(expected - found)}")
PY

echo "===== FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  tests/test_analysis_history_policy.py \
  tests/test_security_analysis_api.py

echo "PHASE_2_RETEST_COMPLETE"
