# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.2 Direct-Call Tests
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: run the 4 direct API function tests
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_security_analysis_api.TestSecurityAnalysisAPI -v
