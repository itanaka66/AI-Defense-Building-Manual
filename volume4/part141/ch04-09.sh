# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 141 — Chapter 4: The Independent Verification Service and API
# Section: 4.1 The State of Production
# Run on: VM 230
# Script 9 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production audit log schema and principal_id migration
# Changes: none

grep -n -C 4 -E 'actor_principal_id|CREATE TABLE IF NOT EXISTS audit_logs|ALTER TABLE audit_logs' /opt/ai-defense-manager/app/services/analysis_history.py
