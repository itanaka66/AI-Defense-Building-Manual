# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.3 Fixing the Calls in the Analysis API Test
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the identity argument is passed to the Wazuh analysis function
# Changes: none

grep -n -B2 -A2 'analyze_wazuh_events(request' /opt/ai-defense-manager/tests/test_security_analysis_api.py
