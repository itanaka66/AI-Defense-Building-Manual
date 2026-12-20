# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 3: Adding Execution States
# Section: 3.1 What Is Missing
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY ====="
grep -nE '^def |^class |status|claimed|executing|succeeded|failed|ttl|timeout|cancel|expire|recover|rollback' \
  app/services/execution_gateway.py

echo
echo "===== 2. APPROVAL SERVICE ====="
grep -nE '^def |^class |approved|rejected|pending|cancel|revoke|rollback' \
  app/services/action_approval.py

echo
echo "===== 3. API ROUTES ====="
grep -RInE 'approve|reject|cancel|revoke|execution|timeout|expire|recover' \
  app/api app/main.py --include='*.py'

echo
echo "===== 4. EXECUTION TEST COVERAGE ====="
grep -nE '^    def test_|cancel|revoke|timeout|expire|recover|finish|start|claim' \
  tests/test_execution_gateway.py

echo
echo "===== 5. RELATED EXECUTION / TTL IMPLEMENTATIONS ====="
grep -RInE 'execution_records|finish_execution|start_execution|claim_execution|ttl_seconds|expires_at|unblock|firewall' \
  app tests --include='*.py' | head -240

echo
echo "===== 6. SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
