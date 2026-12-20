# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 7 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve before fixing the recovery test fixture
# Changes: creates 1 backup of the shadow test file

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-recovery-fixture-audit-principal
