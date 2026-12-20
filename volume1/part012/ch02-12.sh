# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 2: Investigating Why No Response Came Back
# Section: 2.3 Adding the Setting That Turns Off Thinking Mode
# Run on: VM 230 ai-defense-manager (root)
# Script 12 of chapter 2 in this part

sed -i '/"stream": False,/a\        "think": False,' /opt/ai-defense-manager/app/services/ai_analysis.py
