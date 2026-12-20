# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 2: Examining the API and How History Is Saved
# Section: 2.2 The Problem with Saving History
# Run on: VM 230
# Script 5 of chapter 2 in this part

ROOT=/opt/ai-defense-manager

echo "===== ACTION HISTORY SCHEMA CONSTRAINTS ====="
nl -ba "$ROOT/app/services/analysis_history.py" | sed -n '1,110p'
echo
echo "===== ACTION AND APPROVAL SCHEMA ====="
nl -ba "$ROOT/app/schemas/action.py" | sed -n '1,120p'
echo
echo "===== HISTORY MODULE END ====="
nl -ba "$ROOT/app/services/analysis_history.py" | sed -n '220,240p'
