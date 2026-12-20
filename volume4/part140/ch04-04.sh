# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 140 — Chapter 4: Analysis History
# Run on: VM 230
# Script 4 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB path in the staging file
# Changes: none (read-only)

grep -n '^DB_PATH' /var/tmp/analysis_history.production.py
