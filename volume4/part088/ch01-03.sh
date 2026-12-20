# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 1: The Current Design
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION GATEWAY: REMAINING IMPLEMENTATION ====="
sed -n '160,460p' app/services/execution_gateway.py

echo
echo "===== RECOVERY API ====="
sed -n '1,240p' app/api/recovery.py

echo
echo "===== EXECUTION GATEWAY TEST COVERAGE ====="
grep -n '^    def test_' tests/test_execution_gateway.py
