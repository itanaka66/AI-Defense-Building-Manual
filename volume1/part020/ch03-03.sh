# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.1 The Current Design
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager && grep -R -n "analysis_history\|ai_analysis" app --include="*.py"
