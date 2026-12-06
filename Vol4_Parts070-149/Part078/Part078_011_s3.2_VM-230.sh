set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. ANALYSIS HISTORY: PROPOSAL PERSISTENCE ====="
sed -n '120,275p' app/services/analysis_history.py

echo
echo "===== 2. APPROVAL TESTS: DATABASE FIXTURES ====="
grep -n -A35 -B10 -E \
  'action_proposals|action_approvals|proposal_id|run_id' \
  tests/test_action_approval.py

echo
echo "===== 3. HISTORY POLICY TESTS: ACTION PERSISTENCE ====="
sed -n '1,260p' tests/test_analysis_history_policy.py

echo
echo "===== 4. ACTION SCHEMA AND MIGRATION REFERENCES ====="
grep -RInE --include='*.py' \
  'ALTER TABLE|CREATE TABLE.*action_|proposal_id|approval_id|run_id' \
  app

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
