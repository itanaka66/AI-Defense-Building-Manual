# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 2: Checking the Approval API in Isolation
# Section: 2.1 How the DB Location Is Set
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. ANALYSIS HISTORY CONNECTION ====="
sed -n '1,145p' app/services/analysis_history.py

echo
echo "===== 2. DATABASE INITIALIZATION SCHEMA ====="
sed -n '145,280p' app/services/analysis_history.py

echo
echo "===== 3. TOKEN AUTHENTICATION IMPLEMENTATION ====="
sed -n '140,240p' app/services/api_tokens.py

echo
echo "===== 4. API AUTH DEPENDENCY ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== 5. APPROVAL TEST DATABASE SCHEMA ====="
sed -n '1,90p' tests/test_action_approval.py

echo
echo "ISOLATED_DATABASE_SCHEMA_INSPECTION_COMPLETE"
