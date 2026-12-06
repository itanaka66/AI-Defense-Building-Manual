# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the success-case authentication mock of the HTTP tests principal-aware
# Changes: staging file in /var/tmp only

sed -i 's/patch("app.core.api_auth.verify_token", return_value=True)/patch("app.core.api_auth.authenticate_token", return_value={"token_id": self.token_id, "principal_id": "approval-operator"})/g' /var/tmp/test_action_approval_principal.py
