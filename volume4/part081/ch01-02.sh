# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 1: How Authentication Currently Works
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUTH IMPLEMENTATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 2. MAIN ROUTER REGISTRATION ====="
sed -n '1,260p' app/main.py

echo
echo "===== 3. TOKEN SCOPE TESTS ====="
grep -n -A12 -B8 -E 'ALLOWED_SCOPES|approve|invalid_scope|scope' \
  tests/test_api_tokens.py

echo
echo "===== 4. APPROVAL INTEGRATION TEST IMPORTS AND SETUP ====="
sed -n '1,150p' tests/test_approval_integration.py

echo
echo "===== 5. EXECUTION RECOVERY SERVICE SIGNATURE ====="
grep -n -A100 '^def resolve_execution_recovery' \
  app/services/execution_gateway.py
