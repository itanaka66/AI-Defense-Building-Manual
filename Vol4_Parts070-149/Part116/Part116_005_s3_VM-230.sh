# Run on: ai-defense-manager VM
# Run as: root
# Purpose: integration tests of the execution, dry-run and verification APIs
# Changes: none (test DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_api \
  tests.test_dry_run_api \
  tests.test_execution_verification_api -v
