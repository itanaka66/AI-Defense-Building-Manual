# Run on: ai-defense-manager VM
# Run as: root
# Purpose: locate the argument line to update
# Changes: none

grep -n -E '^[[:space:]]*True,|resolve\.assert_called_once_with|resolve\.call_args' /var/tmp/test_recovery_api_principal.py
