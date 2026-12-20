# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 71 — Chapter 1: The Event Correlation Agent
# Section: 1.3 Fixing the Test Import
# Run on: VM 230
# Script 2 of chapter 1 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager
TEST="$ROOT/tests/test_incident_correlation_agent.py"

echo "===== VM230: FIX SECURITY EVENT TEST IMPORT ====="

echo
echo "--- 1. Verify current import ---"
grep -n 'app.schemas.*SecurityEvent' "$TEST"

echo
echo "--- 2. Apply the one-line import correction ---"
sed -i \
  's/from app\.schemas\.events import SecurityEvent/from app.schemas.security_event import SecurityEvent/' \
  "$TEST"

chown root:root "$TEST"
chmod 0640 "$TEST"

echo
echo "--- 3. Verify corrected import ---"
grep -n 'app.schemas.*SecurityEvent' "$TEST"

echo
echo "--- 4. Run incident correlation tests ---"
cd "$ROOT"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_incident_correlation_agent.py' -v

echo
echo "--- 5. Run complete unit test suite ---"
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" \
  -p 'test_*.py' -v

echo
echo "--- 6. Confirm file metadata ---"
stat -c '%n | %U:%G | %a | %s bytes' "$TEST"

echo
echo "INCIDENT_CORRELATION_IMPORT_FIX_COMPLETE"
