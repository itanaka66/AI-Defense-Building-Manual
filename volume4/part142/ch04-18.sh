# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 4: Tests for the Approval Service and API
# Section: 4.2 Fixing a Working Copy
# Run on: VM 230
# Script 18 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the real authentication format check in the malformed token test
# Changes: staging file in /var/tmp only

sed -i '/with patch("app.core.api_auth.authenticate_token", return_value={"token_id": self.token_id, "principal_id": "approval-operator"}):/{
/with patch/{
N
s/with patch("app.core.api_auth.authenticate_token", return_value={"token_id": self.token_id, "principal_id": "approval-operator"}):\n            response = self.post(/response = self.post(/
}
}' /var/tmp/test_action_approval_principal.py
