# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 2: The Approval Integration Test
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the applied result and permissions
# Changes: none

cmp /var/tmp/test_approval_integration.production.py /opt/ai-defense-manager/tests/test_approval_integration.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/tests/test_approval_integration.py
