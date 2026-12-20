# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 2: Fixing the Mismatch in the Input Passed to the AI
# Section: 2.3 Fixing and Testing
# Run on: VM 230
# Script 5 of chapter 2 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== TARGETED TEST ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover -s "$ROOT/tests" -p 'test_ai_analysis_payload.py' -v
echo "TARGETED_EXIT=$?"

echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover -s "$ROOT/tests" -p 'test_*.py' -v
echo "FULL_EXIT=$?"

echo "===== FILE HASHES ====="
sha256sum "$ROOT/app/services/ai_analysis.py" "$ROOT/tests/test_ai_analysis_payload.py"

echo "===== SERVICE STATE ====="
systemctl show ai-defense-manager.service -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo "===== COMPLETE ====="
