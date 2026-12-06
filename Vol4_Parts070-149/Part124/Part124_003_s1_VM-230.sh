# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression tests of the verification API
# Changes: none (shadow tests run only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_api -v
