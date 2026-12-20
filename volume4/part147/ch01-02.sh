# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 1: The Regression Test
# Section: 1.1 The Test and the Save Code
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the arguments of save_analysis and how the principal ID is passed
# Changes: none (read-only)
grep -n -A 18 -B 5 'def save_analysis' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
