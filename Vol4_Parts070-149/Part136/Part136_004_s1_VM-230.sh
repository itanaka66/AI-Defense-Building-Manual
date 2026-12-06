# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the pre-fix backup of the test file
# Changes: none

cmp -s /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-audit-principal-test && echo "TEST_BACKUP_MATCH"
