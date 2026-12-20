# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 1: Examining the Current Design
# Section: 1.1 Action Proposals and Approvals
# Run on: VM 230
# Script 2 of chapter 1 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. ANALYSIS HISTORY IMPLEMENTATION ====="
sed -n '1,360p' app/services/analysis_history.py

echo
echo "===== 2. ANALYSIS HISTORY TESTS ====="
sed -n '1,280p' tests/test_analysis_history_policy.py

echo
echo "===== 3. ACTION AND APPROVAL SCHEMA ====="
sed -n '1,180p' app/schemas/action.py

echo
echo "===== 4. DATABASE TABLE DEFINITIONS (SOURCE ONLY) ====="
grep -R -n -E \
'CREATE TABLE|CREATE INDEX|analysis_history|action_proposals|approvals|approval' \
app --include='*.py' | head -220

echo
echo "READ_ONLY_HISTORY_INSPECTION=COMPLETE"
