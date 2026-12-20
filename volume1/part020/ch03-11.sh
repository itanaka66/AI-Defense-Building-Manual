# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.6 Checking Saving with a Temporary DB
# Run on: ai-defense-manager VM 230 (root)
# Script 11 of chapter 3 in this part

cd /opt/ai-defense-manager && grep -n -A 100 "^def save_analysis" app/services/analysis_history.py
