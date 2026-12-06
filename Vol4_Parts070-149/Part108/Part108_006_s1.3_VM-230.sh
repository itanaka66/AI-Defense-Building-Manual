# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow recovery API integration tests
# Purpose: verify principal independence, old-record rejection and the audit log
# Read-only: tests using a temporary SQLite DB only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_recovery_api -v
