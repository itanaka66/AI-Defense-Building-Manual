# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 133 — Chapter 1: Checking the Migration
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: search for schema additions and migration of audit_logs.reason
# Changes: none

grep -R -n -E 'ALTER TABLE audit_logs|audit_logs.*reason|reason.*audit_logs' /var/tmp/ai-defense-manager-shadow/app /var/tmp/ai-defense-manager-shadow/tests
