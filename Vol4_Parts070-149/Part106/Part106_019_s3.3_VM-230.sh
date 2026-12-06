# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow tests.test_execution_gateway
# Purpose: check for regressions in existing functionality from principal support
# Read-only: test runs only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v
