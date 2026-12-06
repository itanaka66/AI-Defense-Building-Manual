cd /opt/ai-defense-manager || exit 1

echo "===== 1. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
TEST_EXIT=$?
echo "FULL_TEST_EXIT=$TEST_EXIT"

echo
echo "===== 2. EXECUTION GATEWAY SOURCE CHECK ====="
grep -nE \
  'def (claim_execution|start_execution|finish_execution)|BEGIN IMMEDIATE|UNIQUE|temporary_block_ip|requires_human_approval' \
  app/services/execution_gateway.py

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState

exit "$TEST_EXIT"
