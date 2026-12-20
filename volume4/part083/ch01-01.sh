# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 1: Reviewing the Execution Gateway
# Section: 1.1 How Cancellation, Recovery and Timeouts Work
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. CANCELLATION IMPLEMENTATION ====="
sed -n '400,530p' app/services/execution_gateway.py

echo
echo "===== 2. RECOVERY IMPLEMENTATION ====="
sed -n '525,665p' app/services/execution_gateway.py

echo
echo "===== 3. TIMEOUT IMPLEMENTATION ====="
sed -n '660,805p' app/services/execution_gateway.py

echo
echo "===== 4. DATABASE WRAPPERS ====="
sed -n '790,880p' app/services/execution_gateway.py

echo
echo "===== 5. EXECUTION TEST CASE INVENTORY ====="
grep -nE '^[[:space:]]*def test_' tests/test_execution_gateway.py

echo
echo "===== 6. EXECUTION API ROUTES ====="
grep -RInE 'execution|recovery|cancel' app/api \
  --include='*.py'
