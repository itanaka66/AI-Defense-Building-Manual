# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.3 Adding Boundary Tests
# Run on: VM 230
# Script 18 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: root-only tests on API token file permissions and protection
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && PYTHONDONTWRITEBYTECODE=1 /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_token_file_security -v
