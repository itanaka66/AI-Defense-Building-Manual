# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the recovery test backup is complete
# Changes: none

cmp /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py.pre-audit-principal
