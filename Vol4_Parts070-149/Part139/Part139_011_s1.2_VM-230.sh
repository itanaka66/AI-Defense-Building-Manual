# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression tests of the execution gateway, API and timeout monitoring
# Changes: none (test run. No effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_gateway tests.test_execution_api tests.test_execution_timeout_monitor tests.test_execution_verification_api tests.test_recovery_api -q'
