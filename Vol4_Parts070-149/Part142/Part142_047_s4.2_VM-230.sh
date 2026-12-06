# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the invalid token test to the new authentication method
# Changes: staging file in /var/tmp only

sed -i 's/patch("app.core.api_auth.verify_token", return_value=False)/patch("app.core.api_auth.authenticate_token", return_value=None)/' /var/tmp/test_action_approval_principal.py
