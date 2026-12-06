# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the shadow test file before adding audit principal tests
# Changes: creates 1 new shadow backup file. Test source and production unchanged

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-audit-principal-test
