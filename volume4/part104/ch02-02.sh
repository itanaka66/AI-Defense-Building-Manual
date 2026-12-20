# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 2: Issuing, Listing and the CLI
# Section: 2.1 Issuing
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: all shadow tests
# Purpose: regression test after adding principal_id
# Read-only: source, production DB and shadow DB are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

PYTHONPATH=. /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -q
