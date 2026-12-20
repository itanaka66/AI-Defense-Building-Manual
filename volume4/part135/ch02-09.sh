# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.3 Tests for the Recovery API
# Run on: VM 230
# Script 9 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the recovery audit log SELECT and principal check
# Changes: none

sed -n '115,140p' /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py
