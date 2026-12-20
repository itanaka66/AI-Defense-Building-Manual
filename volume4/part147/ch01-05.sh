# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 1: The Regression Test
# Section: 1.3 Adding the Test
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the definition of the audit_logs table
# Changes: none (read-only)
grep -n -A 22 -B 5 'CREATE TABLE.*audit_logs' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
