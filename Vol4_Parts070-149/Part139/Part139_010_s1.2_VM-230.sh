# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the existing tests related to the main.py changes
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_request_body_limit tests.test_config tests.test_readiness tests.test_execution_api tests.test_execution_verification_api tests.test_dry_run_api -q'
