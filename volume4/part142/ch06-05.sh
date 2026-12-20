# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 6: The Recovery API Tests
# Run on: VM 230
# Script 5 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the destination for the new test file
# Changes: none

test ! -e /opt/ai-defense-manager/tests/test_recovery_api_principal.py && echo "Target path is available"
