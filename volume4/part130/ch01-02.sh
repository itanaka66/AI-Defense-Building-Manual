# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 130 — Chapter 1: Re-running the Execution, Verification and Recovery Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: integrated re-verification of the whole shadow test suite
# Changes: none

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
