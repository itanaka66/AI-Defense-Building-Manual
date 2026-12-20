# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 1: The Wazuh API Tests
# Section: 1.2 A Temporary DB and Real Tokens
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the imports needed for authentication tests using a temporary DB
# Changes: only the top of the shadow test file

sed -i '1i import tempfile\nfrom pathlib import Path\n\nfrom app.services import analysis_history, api_tokens' \
  /var/tmp/ai-defense-manager-shadow/tests/test_wazuh_api_edges.py
