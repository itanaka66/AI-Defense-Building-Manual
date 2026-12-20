# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 3: Improving the AI Analysis Service
# Section: 3.1 Checking the Current Contents
# Run on: VM 230 ai-defense-manager (root)
# Script 1 of chapter 3 in this part

grep -n -A 8 -B 3 '"stream"' /opt/ai-defense-manager/app/services/ai_analysis.py
