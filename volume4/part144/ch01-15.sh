# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.3 Placing It in Production
# Run on: VM 230
# Script 15 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Recovery API test
# Changes: creates a backup file

cp -a /opt/ai-defense-manager/tests/test_recovery_api.py /opt/ai-defense-manager/tests/test_recovery_api.py.pre-principal
