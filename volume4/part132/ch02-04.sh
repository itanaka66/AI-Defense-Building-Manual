# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.1 Creating the Tests
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: run the 6 dedicated RequestBodyLimitMiddleware tests
# Changes: none (PYTHONDONTWRITEBYTECODE=1 suppresses cache generation)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_request_body_limit -v'
