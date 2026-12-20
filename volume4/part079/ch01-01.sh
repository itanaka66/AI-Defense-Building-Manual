# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 1: Adding Production DB Connections to the Gateway
# Section: 1.1 The Current Design
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY SOURCE ====="
sed -n '1,320p' app/services/execution_gateway.py

echo
echo "===== 2. DATABASE CONNECTION IMPLEMENTATION ====="
sed -n '75,130p' app/services/analysis_history.py

echo
echo "===== 3. APPROVAL TRANSACTION IMPLEMENTATION ====="
sed -n '1,260p' app/services/action_approval.py

echo
echo "===== 4. EXECUTION GATEWAY TEST COVERAGE ====="
grep -n -E \
  'def test_|BEGIN|commit|rollback|foreign_keys|audit_logs|claim_execution|start_execution|finish_execution' \
  tests/test_execution_gateway.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
