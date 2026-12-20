# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the DB migration test before changing it
# Changes: one backup file created in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py.pre-audit-principal
