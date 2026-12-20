# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 5: The Execution Gateway Tests
# Run on: VM 230
# Script 4 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the production test file
# Changes: creates a new backup file. The original is not changed

cp -a /opt/ai-defense-manager/tests/test_execution_gateway.py /opt/ai-defense-manager/tests/test_execution_gateway.py.pre-principal
