# Run on: ai-defense-manager VM
# Run as: root
# Purpose: change the malformed-token mock to None
# Changes: line 66 of the working copy in /var/tmp only

sed -i '66c\        with patch("app.core.api_auth.authenticate_token", return_value=None):' /var/tmp/test_recovery_api_principal.py
