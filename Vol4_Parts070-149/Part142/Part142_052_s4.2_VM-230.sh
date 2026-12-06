# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the authentication mock of the insufficient-scope test
# Changes: staging file in /var/tmp only

sed -i 's/"app.core.api_auth.verify_token",/"app.core.api_auth.authenticate_token",/' /var/tmp/test_action_approval_principal.py
