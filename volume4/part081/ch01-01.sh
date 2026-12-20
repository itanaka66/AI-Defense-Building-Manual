# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 81 — Chapter 1: How Authentication Currently Works
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPROVAL API ROUTER ====="
sed -n '1,280p' app/api/approvals.py

echo
echo "===== 2. API TOKEN SCOPE DEFINITIONS ====="
grep -n -A35 -B12 -E 'ALLOWED_SCOPES|def .*scope|def issue|def verify' \
  app/services/api_tokens.py

echo
echo "===== 3. AUTHENTICATION DEPENDENCIES ====="
grep -R -n -A25 -B8 -E 'def require_scope|def verify_token|require_scope\\(' \
  app/core app/api

echo
echo "===== 4. ROUTER REGISTRATION ====="
grep -n -A12 -B8 'approvals\\|include_router' app/main.py

echo
echo "===== 5. APPROVAL HTTP TEST STRUCTURE ====="
grep -n -A35 -B8 -E '^class TestApprovalHTTP|scope|_actor|approve_http|reject_http' \
  tests/test_action_approval.py

echo
echo "===== 6. APPROVAL INTEGRATION TEST STRUCTURE ====="
sed -n '1,300p' tests/test_approval_integration.py
