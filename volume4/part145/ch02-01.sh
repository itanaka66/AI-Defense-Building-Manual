# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 145 — Chapter 2: The Schema Migration
# Section: 2.1 The Migration Code
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB initialization at startup and the callers of the migration functions
# Changes: none (read-only)

sed -n '75,115p' /opt/ai-defense-manager/app/main.py && grep -R -nE 'def initialize_|initialize_execution_schema|initialize_verification_schema|migrate_' /opt/ai-defense-manager/app/services /opt/ai-defense-manager/app/main.py
