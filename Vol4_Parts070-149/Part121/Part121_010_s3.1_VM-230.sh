# Run on: ai-defense-manager VM
# Run as: root (tests as the ai-defense service user)
# Purpose: re-verify execution verification initialization and related tests
# Changes: none (test DB only; production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest \
  tests.test_execution_verification_service \
  tests.test_execution_verification_api -v
