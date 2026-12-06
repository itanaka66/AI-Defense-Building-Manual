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
