# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the failing execution verification API test and its DB fixture
# Changes: none (source display only)

sed -n '1,145p' /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_api.py
