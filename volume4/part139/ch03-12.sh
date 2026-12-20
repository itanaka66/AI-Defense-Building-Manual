# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 12 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root (the check process as ai-defense)
# Purpose: check that the service user can read the fixed files
# Changes: none (read-only)

runuser -u ai-defense -- sh -c 'test -r /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py && test -r /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py && echo "PASS: Shadow source and test files are readable"'
