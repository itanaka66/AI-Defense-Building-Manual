# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 5: The Execution Gateway Tests
# Run on: VM 230
# Script 2 of chapter 5 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check that existing tests are kept and what is added or removed
# Changes: none

diff -u <(grep -E '^[[:space:]]+def test_' /opt/ai-defense-manager/tests/test_execution_gateway.py) <(grep -E '^[[:space:]]+def test_' /var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py)
