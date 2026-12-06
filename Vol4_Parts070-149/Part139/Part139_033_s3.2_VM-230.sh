# Run on: ai-defense-manager VM
# Run as: root (the check process as ai-defense)
# Purpose: check that the service user can read the fixed files
# Changes: none (read-only)

runuser -u ai-defense -- sh -c 'test -r /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py && test -r /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py && echo "PASS: Shadow source and test files are readable"'
