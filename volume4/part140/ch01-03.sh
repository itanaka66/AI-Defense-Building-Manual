# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 1: Deciding the Scope
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production execution migration transaction
# Changes: none (read-only)

grep -n -A 100 '^def migrate_execution_schema' /opt/ai-defense-manager/app/services/execution_gateway.py
