# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 6: The Recovery API Tests
# Run on: VM 230
# Script 3 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: compare what the recovery API tests add and remove
# Changes: none

diff -u <(grep -E '^[[:space:]]+def test_' /opt/ai-defense-manager/tests/test_recovery_api.py) <(grep -E '^[[:space:]]+def test_' /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py)
