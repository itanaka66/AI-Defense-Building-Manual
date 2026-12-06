# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow API authentication tests
# Purpose: run the 7 existing and 4 new authentication tests
# Read-only: test runs only. No source, DB or production environment changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_api_auth -v
