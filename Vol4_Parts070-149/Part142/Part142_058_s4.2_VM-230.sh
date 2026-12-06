# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a principal-aware authentication mock to the overlong reason test
# Changes: staging file in /var/tmp only

sed -i '/def test_overlong_approval_reason_is_rejected(self):/a\        with patch("app.core.api_auth.authenticate_token", return_value={"token_id": self.token_id, "principal_id": "approval-operator"}):' /var/tmp/test_action_approval_principal.py
