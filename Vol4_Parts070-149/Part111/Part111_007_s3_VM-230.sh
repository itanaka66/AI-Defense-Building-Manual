# Run on: ai-defense-manager VM
# Run as: root
# Purpose: rerun all tests of the shadow execution verification service
# Changes: none (tests only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_verification_service -v
