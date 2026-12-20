# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 2: The Approval Integration Test
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: review the difference from the production test
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_approval_integration.py /var/tmp/test_approval_integration.production.py
