# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 3: Migrating the Verification Records Table from Its Old Form
# Section: 3.2 The Fix
# Run on: VM 230
# Script 2 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the schema initialization and trigger creation order
# Changes: none (read-only)

sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/app/services/execution_verification.py
