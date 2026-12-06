# Run on: ai-defense-manager VM
# Run as: root
# Purpose: copy the existing Recovery API test for shadow fixes
# Changes: creates a working file in /var/tmp only. Production is not changed

cp -a /opt/ai-defense-manager/tests/test_recovery_api.py /var/tmp/test_recovery_api_principal.py
