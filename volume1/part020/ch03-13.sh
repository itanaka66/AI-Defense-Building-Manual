# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.6 Checking Saving with a Temporary DB
# Run on: ai-defense-manager VM 230 (root)
# Script 13 of chapter 3 in this part

cd /opt/ai-defense-manager && sed -n '1,240p' app/schemas/analysis.py && sed -n '1,220p' app/schemas/analysis_proposal.py
