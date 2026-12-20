# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the execution verification source before fixing it
# Changes: creates 1 backup file in the shadow. No effect on production

test ! -e /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix && cp -a /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix && echo "Backup created"
