# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 146 — Chapter 2: AI Analysis Test
# Section: 2.3 Two Problems Found
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the INSERT code for analysis history and audit logs
# Changes: none (read-only)
sed -n '250,365p' /opt/ai-defense-manager/app/services/analysis_history.py
