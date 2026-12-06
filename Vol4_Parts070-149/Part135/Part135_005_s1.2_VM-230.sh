# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the recovery API test before changing it
# Changes: creates 1 backup of the shadow test file

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py.pre-db-error-test
