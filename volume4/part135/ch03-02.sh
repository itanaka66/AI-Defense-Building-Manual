# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the migration test backup is complete
# Changes: none

cmp /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-audit-principal
