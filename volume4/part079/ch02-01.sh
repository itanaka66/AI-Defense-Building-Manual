# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 2: Re-checking When Execution Starts
# Section: 2.1 Safety Audit
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY ====="
sed -n '1,360p' app/services/execution_gateway.py

echo
echo "===== 2. APPROVAL SERVICE ====="
sed -n '1,280p' app/services/action_approval.py

echo
echo "===== 3. EXECUTION DATABASE SCHEMA ====="
grep -n -A30 -B5 -E \
  'CREATE TABLE IF NOT EXISTS (action_proposals|action_approvals|execution_records)|CREATE TABLE IF NOT EXISTS audit_logs' \
  app/services/analysis_history.py

echo
echo "===== 4. EXECUTION TESTS ====="
sed -n '1,360p' tests/test_execution_gateway.py

echo
echo "===== 5. RELATED STATE / CANCELLATION SEARCH ====="
grep -R -n -E \
  'cancel_execution|revoke_approval|execution.*timeout|expires_at|expires.*ttl|execution_records|status.*executing' \
  app tests --include='*.py' \
  --exclude-dir='__pycache__' | head -160

echo
echo "===== 6. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
