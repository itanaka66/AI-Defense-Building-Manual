# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 5: The Execution Gateway Tests
# Run on: VM 230
# Script 5 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: place the verified shadow test in the production tests
# Changes: test_execution_gateway.py only

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py /opt/ai-defense-manager/tests/test_execution_gateway.py
