# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 142 — Chapter 2: The Approval Integration Test
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before updating the integration test
# Changes: creates 1 backup file

cp -a /opt/ai-defense-manager/tests/test_approval_integration.py /opt/ai-defense-manager/tests/test_approval_integration.py.pre-principal
