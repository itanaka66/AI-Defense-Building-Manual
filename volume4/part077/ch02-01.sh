# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 2: Checking the Approval API in Isolation
# Section: 2.1 How the DB Location Is Set
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE PATH CONFIGURATION ====="
grep -n -E 'DB_PATH|DATABASE|sqlite3.connect|_connection' \
  app/services/analysis_history.py app/services/api_tokens.py

echo
echo "===== 2. APPLICATION SETTINGS DEFINITIONS ====="
sed -n '1,240p' app/core/config.py

echo
echo "===== 3. TEST DATABASE ISOLATION PATTERNS ====="
grep -R -n --include='test_*.py' \
  -E 'TemporaryDirectory|:memory:|DB_PATH|_connection|patch\(' \
  tests | head -160

echo
echo "===== 4. APPROVAL SERVICE DATABASE DEPENDENCY ====="
sed -n '1,240p' app/services/action_approval.py

echo
echo "===== 5. TOKEN SERVICE DATABASE DEPENDENCY ====="
sed -n '1,110p' app/services/api_tokens.py

echo
echo "ISOLATED_TEST_ENVIRONMENT_DISCOVERY_COMPLETE"
