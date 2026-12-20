# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 2: Going Through the Real Orchestrator
# Section: 2.1 Processing Order and External Connections
# Run on: VM 230
# Script 3 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== ANALYSIS ROUTE ====="
sed -n '1,180p' "$SHADOW/app/api/analysis.py"

echo
echo "===== THREAT ANALYSIS ====="
sed -n '1,180p' "$SHADOW/app/agents/threat_analysis.py"

echo
echo "===== LOG ANALYSIS SERVICE ====="
sed -n '1,240p' "$SHADOW/app/agents/log_analysis.py"

echo
echo "===== ANALYSIS REQUEST SCHEMA ====="
sed -n '1,260p' "$SHADOW/app/schemas/analysis.py"

echo
echo "===== PROPOSAL SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/analysis_proposal.py"
