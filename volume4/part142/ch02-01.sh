# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 2: The Approval Integration Test
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check differences in the main tests between production and the shadow
# Changes: none

diff -u /opt/ai-defense-manager/tests/test_approval_integration.py /var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py
