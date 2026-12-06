# Run on: ai-defense-manager VM
# Run as: root
# Purpose: inspect the authentication mock and call checks of the shadow test
# Changes: none (read-only)

sed -n '35,115p' /var/tmp/test_recovery_api_principal.py
