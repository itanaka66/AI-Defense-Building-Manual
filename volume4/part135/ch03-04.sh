# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the change difference of the existing-log retention test
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-audit-principal /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
