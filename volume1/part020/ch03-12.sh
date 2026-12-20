# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.6 Checking Saving with a Temporary DB
# Run on: ai-defense-manager VM 230 (root)
# Script 12 of chapter 3 in this part

cd /opt/ai-defense-manager && sed -n '65,120p' app/services/analysis_history.py && sed -n '209,290p' app/services/analysis_history.py
