# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.3 Tests for the Recovery API
# Run on: VM 230
# Script 8 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the actual changes to the recovery test file
# Changes: none

sed -n '39,53p' /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py
