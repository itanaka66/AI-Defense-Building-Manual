# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 2: Investigating Why No Response Came Back
# Section: 2.3 Adding the Setting That Turns Off Thinking Mode
# Run on: VM 230 ai-defense-manager (root)
# Script 13 of chapter 2 in this part

grep -n -A 8 -B 3 '"stream"' /opt/ai-defense-manager/app/services/ai_analysis.py
