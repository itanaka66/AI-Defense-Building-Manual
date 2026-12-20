# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 1: The Regression Test
# Section: 1.1 The Test and the Save Code
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the rest of the shadow test file
# Changes: none (read-only)
sed -n '150,300p' /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py
