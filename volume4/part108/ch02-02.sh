# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 108 — Chapter 2: Approval
# Section: 2.1 The API
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow approval API integration tests
# Purpose: verify authentication, approval and audit log after making the principal ID required
# Read-only: only a temporary test DB is used. Production DB and services are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_approval_integration -v
