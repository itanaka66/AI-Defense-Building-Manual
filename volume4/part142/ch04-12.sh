# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 12 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the success-case authentication mock of the HTTP tests principal-aware
# Changes: staging file in /var/tmp only

sed -i 's/patch("app.core.api_auth.verify_token", return_value=True)/patch("app.core.api_auth.authenticate_token", return_value={"token_id": self.token_id, "principal_id": "approval-operator"})/g' /var/tmp/test_action_approval_principal.py
