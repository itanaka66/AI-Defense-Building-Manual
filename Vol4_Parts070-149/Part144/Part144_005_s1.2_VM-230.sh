# Run on: ai-defense-manager VM
# Run as: root
# Purpose: update the authentication mock target in the shadow copy
# Changes: /var/tmp/test_recovery_api_principal.py only

sed -i 's/app\.core\.api_auth\.verify_token/app.core.api_auth.authenticate_token/g' /var/tmp/test_recovery_api_principal.py
