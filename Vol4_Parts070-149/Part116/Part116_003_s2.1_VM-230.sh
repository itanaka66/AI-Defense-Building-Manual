# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run all tests of the verification service
# Changes: none (in-memory test DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
