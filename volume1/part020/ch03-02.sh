# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.1 The Current Design
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && sed -n '1,65p' app/services/analysis_history.py && sed -n '150,195p' app/services/analysis_history.py && sed -n '1,100p' app/services/ai_analysis.py
