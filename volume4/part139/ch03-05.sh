# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the verification tests before fixing them
# Changes: creates 1 backup file in the shadow. No effect on production

test ! -e /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py.pre-legacy-migration-test && cp -a /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py.pre-legacy-migration-test && echo "Backup created"
