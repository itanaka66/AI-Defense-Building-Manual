# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 2: The Approval Integration Test
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of the shadow integration test
# Changes: none

/opt/ai-defense-manager/venv/bin/python -m py_compile /var/tmp/ai-defense-manager-shadow/tests/test_approval_integration.py
