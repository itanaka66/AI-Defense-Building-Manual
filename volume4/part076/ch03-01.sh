# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 3: Approval Tests over HTTP
# Section: 3.1 Adding Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUTH DEPENDENCY IMPLEMENTATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 2. EXISTING HTTP TEST PATTERN ====="
grep -n -A100 -B15 'class TestSecurityAnalysisHTTP' \
  tests/test_security_analysis_api.py

echo
echo "===== 3. APPROVAL ROUTER IMPLEMENTATION ====="
sed -n '1,240p' app/api/approvals.py

echo
echo "===== 4. MAIN APP ROUTER REGISTRATION ====="
grep -n -E 'approvals_router|include_router|FastAPI\\(' app/main.py

echo
echo "===== 5. APPROVAL SERVICE ERROR MAPPING ====="
sed -n '1,220p' app/services/action_approval.py

echo
echo "APPROVAL_HTTP_TEST_DESIGN_INSPECTION_COMPLETE"
