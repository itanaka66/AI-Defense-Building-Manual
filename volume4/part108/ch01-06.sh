# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 1: Recovery
# Section: 1.3 Tests
# Run on: VM 230
# Script 6 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow recovery API integration tests
# Purpose: verify principal independence, old-record rejection and the audit log
# Read-only: tests using a temporary SQLite DB only

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_recovery_api -v
