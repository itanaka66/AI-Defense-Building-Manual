# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 2: Issuing, Listing and the CLI
# Section: 2.3 The CLI
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow tests and the CLI argument definitions
# Purpose: regression test and check that principal-id is required
# Read-only: source, DB and production services are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

echo "===== FULL SHADOW TESTS ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -q

echo "===== CLI ISSUE HELP ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m app.cli.api_tokens issue --help

echo "===== CLI LIST HELP ====="
PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python \
  -m app.cli.api_tokens list --help

echo "VALIDATION_COMPLETE"
