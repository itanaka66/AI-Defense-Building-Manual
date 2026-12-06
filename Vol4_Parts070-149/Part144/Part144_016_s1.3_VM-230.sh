# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware Recovery API test
# Changes: test file only. The original is backed up

install -o root -g root -m 644 /var/tmp/test_recovery_api_principal.py /opt/ai-defense-manager/tests/test_recovery_api.py
