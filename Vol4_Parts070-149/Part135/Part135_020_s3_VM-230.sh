# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the change difference of the existing-log retention test
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-audit-principal /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
