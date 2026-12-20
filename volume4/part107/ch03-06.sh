# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 3: Judging Verification Independence by the Executor's Principal ID
# Section: 3.3 API Integration Tests
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow execution verification API integration tests
# Purpose: confirm independent verification and rejection of self-verification based on the authenticated principal
# Test runs only: no source or DB changes

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_verification_api -v
