# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 9 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the recovery test fixture difference
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-recovery-fixture-audit-principal /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
