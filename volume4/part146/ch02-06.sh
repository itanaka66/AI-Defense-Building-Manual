# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 2: AI Analysis Test
# Section: 2.3 Two Problems Found
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the audit log INSERT code on the shadow side
# Changes: none (read-only)
sed -n '330,365p' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
