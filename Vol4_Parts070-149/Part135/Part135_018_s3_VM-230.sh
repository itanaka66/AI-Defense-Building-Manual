# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the migration test backup is complete
# Changes: none

cmp /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-audit-principal
