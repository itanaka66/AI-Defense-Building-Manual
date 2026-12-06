# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the original Recovery API test
# Changes: creates a backup file

cp -a /opt/ai-defense-manager/tests/test_recovery_api.py /opt/ai-defense-manager/tests/test_recovery_api.py.pre-principal
