# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.3 Building the Monitoring API
# Run on: VM 230
# Script 7 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -v 2>&1 | tail -45
TEST_RC=${PIPESTATUS[0]}
echo "FULL_TEST_EXIT_CODE=$TEST_RC"

echo
echo "===== PYTHON SYNTAX CHECK ====="
./venv/bin/python -m py_compile \
  app/services/dependency_monitor.py \
  app/api/dependencies.py \
  app/main.py \
  tests/test_dependency_monitor.py
SYNTAX_RC=$?
echo "SYNTAX_EXIT_CODE=$SYNTAX_RC"

echo
echo "===== CHANGE SUMMARY ====="
git status --short 2>/dev/null || true
git diff --stat 2>/dev/null || true

echo
echo "===== MONITOR ROUTE AND CHECKS ====="
grep -n -E 'dependencies|check_ollama|check_wazuh_relay|check_database_readiness|timeout=' \
  app/api/dependencies.py app/services/dependency_monitor.py

echo
echo "===== FINAL CHECK ====="
if [ "$TEST_RC" -eq 0 ] && [ "$SYNTAX_RC" -eq 0 ]; then
  echo "RESULT=PASS"
else
  echo "RESULT=FAIL"
fi
