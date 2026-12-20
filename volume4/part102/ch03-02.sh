# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 102 — Chapter 3: Dedicated Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: aidefense
# Target: dedicated tests of the shadow verification service
# Purpose: check the behavior of the 7 added items
# Changes: temporary SQLite in-memory DB only. No source or production DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
