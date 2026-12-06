# Run on: ai-defense-manager VM
# Run as: root
# Purpose: find the exact line number of the malformed-token mock
# Changes: none

grep -n 'authenticate_token.*return_value=' /var/tmp/test_recovery_api_principal.py
