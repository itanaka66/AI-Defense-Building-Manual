# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 11 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check owners and permissions of the fixed files and backups
# Changes: none (read-only)

stat -c '%U:%G %a %n' /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py /var/tmp/ai-defense-manager-shadow/tests/test_execution_verification_service.py.pre-legacy-migration-test
