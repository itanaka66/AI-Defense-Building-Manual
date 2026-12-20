# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 1: The Recovery API Test
# Section: 1.2 Fixing a Working Copy
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the authentication mock target in the shadow copy
# Changes: /var/tmp/test_recovery_api_principal.py only

sed -i 's/app\.core\.api_auth\.verify_token/app.core.api_auth.authenticate_token/g' /var/tmp/test_recovery_api_principal.py
