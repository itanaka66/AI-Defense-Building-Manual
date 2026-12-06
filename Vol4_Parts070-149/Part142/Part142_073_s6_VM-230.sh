# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the destination for the new test file
# Changes: none

test ! -e /opt/ai-defense-manager/tests/test_recovery_api_principal.py && echo "Target path is available"
