# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 3: Token Lifecycle Tests
# Section: 3.1 Approval Records and Tokens
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPROVAL SERVICE ====="
sed -n '1,260p' app/services/action_approval.py

echo
echo "===== 2. APPROVAL API ====="
sed -n '1,260p' app/api/approvals.py

echo
echo "===== 3. TOKEN ISSUE / REVOKE IMPLEMENTATION ====="
grep -nE '^(def |class |ALLOWED_SCOPES|TOKEN_ID_PATTERN)' app/services/api_tokens.py
sed -n '1,165p' app/services/api_tokens.py

echo
echo "===== 4. TOKEN CLI ARGUMENTS AND OUTPUT HANDLING ====="
sed -n '1,280p' app/cli/api_tokens.py

echo
echo "===== 5. AUDIT LOG REFERENCES ====="
grep -RInE 'audit_logs|action_approved|action_rejected|decided_by' \
  app --include='*.py' | head -160

echo
echo "===== 6. APPROVAL TEST COVERAGE ====="
grep -nE '^    def test_|^    async def test_' \
  tests/test_action_approval.py

echo
echo "APPROVAL_AUDIT_AND_TOKEN_REVIEW_COMPLETE"
