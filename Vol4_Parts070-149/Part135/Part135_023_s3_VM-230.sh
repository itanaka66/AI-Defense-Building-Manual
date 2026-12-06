# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve before fixing the recovery test fixture
# Changes: creates 1 backup of the shadow test file

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-recovery-fixture-audit-principal
