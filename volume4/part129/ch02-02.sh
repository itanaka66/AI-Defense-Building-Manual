# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 129 — Chapter 2: The Security Analysis API Tests
# Section: 2.2 Direct-Call Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: preserve the test file in the shadow before editing
# Changes: one backup file created in the shadow

cp -p /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py.pre-auth-fix
