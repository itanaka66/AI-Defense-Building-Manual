# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 148 — Chapter 1: Cause
# Run on: VM 230
# Script 3 of chapter 1 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check the existing AI analysis payload test
# Changes: none (read-only)
sed -n '1,240p' /var/tmp/ai-defense-manager-shadow/tests/test_ai_analysis_payload.py
