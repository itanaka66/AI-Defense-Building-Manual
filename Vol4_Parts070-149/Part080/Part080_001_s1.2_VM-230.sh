cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY FUNCTION LAYOUT ====="
grep -nE '^def |^class ' app/services/execution_gateway.py

echo
echo "===== 2. EXECUTION GATEWAY IMPLEMENTATION ====="
sed -n '90,430p' app/services/execution_gateway.py

echo
echo "===== 3. EXECUTION TESTS ====="
sed -n '1,350p' tests/test_execution_gateway.py
