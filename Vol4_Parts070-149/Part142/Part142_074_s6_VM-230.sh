# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the principal-aware recovery tests
# Changes: new file only

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py /opt/ai-defense-manager/tests/test_recovery_api_principal.py
