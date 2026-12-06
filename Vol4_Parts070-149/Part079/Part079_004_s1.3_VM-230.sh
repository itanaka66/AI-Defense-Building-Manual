cd /opt/ai-defense-manager || exit 1

echo "===== 1. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 2. EXECUTION GATEWAY TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v || exit 1

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v || exit 1

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
