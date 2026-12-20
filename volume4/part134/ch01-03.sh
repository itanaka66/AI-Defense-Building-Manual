# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 134 — Chapter 1: Checking the Problem
# Section: 1.1 Foreign Keys and Rebuilding the Table
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DROP, copy and rename when rebuilding execution_records
# Changes: none

grep -n -A105 -B10 'def _migrate_execution_schema_in_transaction' /var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py
