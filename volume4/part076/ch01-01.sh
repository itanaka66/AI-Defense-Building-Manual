# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 1: Examining the Current Design
# Section: 1.1 Action Proposals and Approvals
# Run on: VM 230
# Script 1 of chapter 1 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. ACTION AND APPROVAL IMPLEMENTATION ====="
grep -R -n -E \
'class .*Action|ApprovalStatus|approval_status|APPROVED|REJECTED|PENDING|approve|reject|execute_action|execute.*block' \
app --include='*.py' | head -260

echo
echo "===== 2. API ROUTERS ====="
find app/api -maxdepth 2 -type f -name '*.py' -print

echo
echo "===== 3. ACTION AND HISTORY RELATED FILES ====="
find app -type f -name '*.py' \
  | grep -E 'action|approval|history|audit|policy'

echo
echo "===== 4. ROUTE REGISTRATION ====="
grep -n -E 'include_router|action_router|approval_router' app/main.py

echo
echo "===== 5. TEST COVERAGE ====="
grep -R -n -E \
'approval_status|approve|reject|ActionProposal|execute_action|idempot|duplicate' \
tests --include='test_*.py' | head -240

echo
echo "READ_ONLY_APPROVAL_WORKFLOW_INSPECTION=COMPLETE"
