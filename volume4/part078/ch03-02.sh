# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 3: The Execution Gateway
# Section: 3.2 How the Data Is Structured
# Run on: VM 230
# Script 2 of chapter 3 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. ACTION PROPOSAL SCHEMA ====="
sed -n '1,240p' app/schemas/action.py

echo
echo "===== 2. ANALYSIS PROPOSAL SCHEMA ====="
sed -n '1,240p' app/schemas/analysis_proposal.py

echo
echo "===== 3. DEFENSE POLICY ====="
sed -n '1,260p' app/agents/defense_policy.py

echo
echo "===== 4. ACTION DATABASE SCHEMA DEFINITIONS ====="
grep -n -A55 -B8 -E \
  'CREATE TABLE IF NOT EXISTS (action_proposals|action_approvals|audit_logs)' \
  app/services/analysis_history.py

echo
echo "===== 5. ACTION PROPOSAL WRITE AND READ CALL SITES ====="
grep -RInE --include='*.py' \
  'action_proposals|action_approvals|ActionProposal|source_analysis_id' \
  app/api app/services app/agents

echo
echo "===== 6. EXECUTION STATE / IDEMPOTENCY REFERENCES ====="
grep -RInE --include='*.py' \
  'execution_status|executed_at|execution_id|idempotency|retry_count|revoked|cancelled|execution_result' \
  app

echo
echo "===== 7. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
