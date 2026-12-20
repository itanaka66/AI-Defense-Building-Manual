# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 5: The Execution Gateway Tests
# Run on: VM 230
# Script 1 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare the test layout of the production and shadow versions
# Changes: none

grep -c '^[[:space:]]*def test_' /opt/ai-defense-manager/tests/test_execution_gateway.py
grep -c '^[[:space:]]*def test_' /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py
diff -u /opt/ai-defense-manager/tests/test_execution_gateway.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py | head -80
