# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 1: Re-running the Execution, Verification and Recovery Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: re-verify the shadow execution API authentication, principal and state transition tests
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest tests.test_execution_api -v
