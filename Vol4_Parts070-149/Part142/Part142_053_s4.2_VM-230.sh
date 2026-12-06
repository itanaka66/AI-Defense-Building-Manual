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
