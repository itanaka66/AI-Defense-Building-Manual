# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the content of the shadow recovery API tests
# Changes: none

sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py
