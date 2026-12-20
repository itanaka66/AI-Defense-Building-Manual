# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.3 Tests for the Recovery API
# Run on: VM 230
# Script 10 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root (test process as ai-defense)
# Purpose: run all recovery API tests
# Changes: none (uses only a temporary test DB)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_recovery_api'
