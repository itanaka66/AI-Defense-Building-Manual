# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 113 — Chapter 2: Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: run the unit tests of the shadow dry-run service
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dry_run_service -v
