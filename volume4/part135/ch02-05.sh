# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 2: Recording the Principal ID in the Recovery Audit Log
# Section: 2.3 Tests for the Recovery API
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the recovery API test file before changing it
# Changes: creates 1 backup file in the shadow. Test itself and production unchanged

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py /var/tmp/ai-defense-manager-shadow/tests/test_recovery_api.py.pre-audit-principal
