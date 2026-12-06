# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the recovery test fixture difference
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-recovery-fixture-audit-principal /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
