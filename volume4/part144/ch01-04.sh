# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: copy the existing Recovery API test for shadow fixes
# Changes: creates a working file in /var/tmp only. Production is not changed

cp -a /opt/ai-defense-manager/tests/test_recovery_api.py /var/tmp/test_recovery_api_principal.py
