# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: check the old schema migration test alone
# Changes: none (uses only an in-memory test DB; no effect on production)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_verification_service.TestExecutionVerificationService.test_legacy_schema_migration_preserves_records_and_adds_guard -v'
