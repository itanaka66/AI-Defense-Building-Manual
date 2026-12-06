cd /opt/ai-defense-manager

echo "===== CLI CURRENT CONTENT ====="
sed -n '1,110p' app/cli/dependency_monitor.py

echo
echo "===== TEST CURRENT CONTENT ====="
sed -n '45,105p' tests/test_dependency_monitor_cli.py

echo
echo "===== CLI SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/cli/dependency_monitor.py tests/test_dependency_monitor_cli.py
echo "PY_COMPILE_EXIT=$?"

echo
echo "===== CLI TESTS (CURRENT STATE) ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_cli -v
