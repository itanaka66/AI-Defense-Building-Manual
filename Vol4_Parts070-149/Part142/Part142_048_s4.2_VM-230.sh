# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the insufficient-scope test to the new authentication method
# Changes: staging file in /var/tmp only

sed -i 's/patch("app.core.api_auth.verify_token",/patch("app.core.api_auth.authenticate_token",/' /var/tmp/test_action_approval_principal.py
