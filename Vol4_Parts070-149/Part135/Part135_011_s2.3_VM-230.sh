# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the recovery API test file before changing it
# Changes: creates 1 backup file in the shadow. Test itself and production unchanged

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py.pre-audit-principal
