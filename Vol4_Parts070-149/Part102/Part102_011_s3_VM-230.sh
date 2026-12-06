# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: dedicated tests of the shadow verification service
# Purpose: check the behavior of the 7 added items
# Changes: temporary SQLite in-memory DB only. No source or production DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
