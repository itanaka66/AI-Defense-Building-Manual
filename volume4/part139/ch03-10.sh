# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 10 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the differences in the 2 fixed files
# Changes: none (read-only)

diff -u /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py.pre-legacy-migration-fix /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py
