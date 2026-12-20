# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 4: Strengthening the IP Blocking Conditions
# Section: 4.2 How the Current Defense Decision Works
# Run on: VM 230
# Script 2 of chapter 4 in this part

ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. DEFENSE POLICY IMPLEMENTATION ====="
sed -n '1,280p' app/agents/defense_policy.py

echo
echo "===== 2. EXISTING POLICY TESTS ====="
sed -n '1,360p' tests/test_defense_policy_agent.py

echo
echo "===== 3. RELATED SCHEMAS AND ENUMS ====="
grep -R -n -E 'class (AIAnalysisProposal|ActionProposal|SecurityEvent|IncidentCluster|RecommendedAction|ActionType)|TEMPORARY_BLOCK_IP|requires_human_approval' \
    app/schemas app/agents --include='*.py' | head -160

echo
echo "===== 4. WORKTREE STATUS ====="
git status --short 2>/dev/null || echo "GIT_STATUS_UNAVAILABLE"

echo
echo "READ_ONLY_INSPECTION=COMPLETE"
