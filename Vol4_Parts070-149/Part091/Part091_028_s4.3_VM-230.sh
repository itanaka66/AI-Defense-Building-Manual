cd /opt/ai-defense-manager

echo "===== AVAILABLE NOTIFICATION TEST FILES ====="
find tests -maxdepth 1 -type f -name 'test_*notification*.py' -printf '%f\n' | sort

echo
echo "===== NOTIFICATION TEST DISCOVERY ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*notification*.py' -v

echo
echo "===== DEPENDENCY MONITOR TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_monitor_history_integration
