# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 6: The Recovery API Tests
# Run on: VM 230
# Script 4 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the content of the shadow recovery API tests
# Changes: none

sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py
