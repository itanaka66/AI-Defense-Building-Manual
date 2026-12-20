# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 1: How Authentication Currently Works
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUTHENTICATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 2. TOKEN SCOPE DEFINITIONS ====="
grep -n -A25 -B10 'ALLOWED_SCOPES' app/services/api_tokens.py

echo
echo "===== 3. MAIN ROUTER REGISTRATION ====="
grep -n -A12 -B8 'include_router\|approvals' app/main.py

echo
echo "===== 4. APPROVAL ROUTER ====="
sed -n '1,240p' app/api/approvals.py

echo
echo "===== 5. APPROVAL HTTP TEST FIXTURES ====="
sed -n '1,260p' tests/test_action_approval.py

echo
echo "===== 6. TOKEN TEST FIXTURES ====="
sed -n '1,180p' tests/test_api_tokens.py

echo
echo "===== 7. RECOVERY SERVICE SIGNATURE ====="
grep -n -A100 '^def resolve_execution_recovery' app/services/execution_gateway.py
