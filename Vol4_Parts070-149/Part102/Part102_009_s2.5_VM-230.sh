# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: shadow execution and approval tests
# Purpose: regression check of the existing gateway and approval flow
# Changes: temporary test DB and memory during test runs only. No source or production DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

echo "===== TEST CLASS / METHOD INVENTORY ====="
grep -n -E '^(class Test|    def test_)' \
  tests/test_execution_gateway.py \
  tests/test_approval_integration.py

echo
echo "===== EXECUTION GATEWAY TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v

echo
echo "===== APPROVAL INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_approval_integration -v
