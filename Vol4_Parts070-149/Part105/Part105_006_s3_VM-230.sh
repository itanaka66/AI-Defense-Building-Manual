# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow tests
# Purpose: overall regression test after adding the verification API
# Read-only: test runs only. No source, DB or production service changes

set -e
cd /var/tmp/ai-defense-manager-shadow

echo "===== FULL SHADOW TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
