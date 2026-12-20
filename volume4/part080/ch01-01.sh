# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 80 — Chapter 1: Cancelling an Execution
# Section: 1.2 Checking the Current Design
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY FUNCTION LAYOUT ====="
grep -nE '^def |^class ' app/services/execution_gateway.py

echo
echo "===== 2. EXECUTION GATEWAY IMPLEMENTATION ====="
sed -n '90,430p' app/services/execution_gateway.py

echo
echo "===== 3. EXECUTION TESTS ====="
sed -n '1,350p' tests/test_execution_gateway.py
