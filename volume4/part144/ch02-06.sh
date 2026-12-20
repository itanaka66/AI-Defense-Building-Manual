# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 144 — Chapter 2: The Analysis API and Wazuh API Tests
# Section: 2.2 Saving the Originals and Replacing
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: apply the principal-aware Analysis API test
# Changes: test file only. The original is backed up

install -o root -g root -m 644 /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py /opt/ai-defense-manager/tests/test_security_analysis_api.py
