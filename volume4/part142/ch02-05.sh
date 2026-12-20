# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 2: The Approval Integration Test
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm exact match with the shadow version
# Changes: none

cmp /var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py /var/tmp/test_approval_integration.production.py
