# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 137 — Chapter 1: Inventory of the Writes
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: thoroughly check where the shadow writes to audit_logs
# Changes: none (search only)

grep -R -n -E 'INSERT INTO audit_logs|INSERT OR .*audit_logs|def _audit|CREATE TABLE.*audit_logs' /var/tmp/ai-defense-manager-shadow/app --include='*.py'
