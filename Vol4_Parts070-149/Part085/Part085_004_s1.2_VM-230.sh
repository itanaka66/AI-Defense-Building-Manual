cd /opt/ai-defense-manager || exit 1

echo "===== POLICY / HISTORY / ORCHESTRATOR TESTS ====="
./venv/bin/python -m unittest -v \
  tests.test_analysis_history_policy \
  tests.test_security_analysis_orchestrator

echo
echo "===== TEST RUN COMPLETE ====="
