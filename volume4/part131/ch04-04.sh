# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 4: Fixing Dependency Monitoring Too
# Run on: VM 230
# Script 4 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: re-check the root-only API token file tests after the additional change
# Changes: none (except cache generation by running tests)

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_api_token_file_security -v
