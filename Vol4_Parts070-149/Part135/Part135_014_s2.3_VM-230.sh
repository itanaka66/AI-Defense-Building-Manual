# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the actual changes to the recovery test file
# Changes: none

sed -n '39,53p' /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py
