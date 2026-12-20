# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 13 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the invalid token test to the new authentication method
# Changes: staging file in /var/tmp only

sed -i 's/patch("app.core.api_auth.verify_token", return_value=False)/patch("app.core.api_auth.authenticate_token", return_value=None)/' /var/tmp/test_action_approval_principal.py
