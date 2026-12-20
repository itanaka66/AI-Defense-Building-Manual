# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 133 — Chapter 1: Checking the Migration
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: search all shadow tests for DB initialization and audit log migration tests
# Changes: none

grep -R -n -E 'initialize_database|ALTER TABLE audit_logs ADD COLUMN reason|PRAGMA table_info\(audit_logs\)' /var/tmp/ai-defense-manager-shadow/tests --include='*.py'
