# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 2: Going Through the Real Orchestrator
# Section: 2.1 Processing Order and External Connections
# Run on: VM 230
# Script 5 of chapter 2 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DEFENSE POLICY ====="
sed -n '1,300p' "$SHADOW/app/agents/defense_policy.py"

echo
echo "===== INCIDENT CORRELATION ====="
sed -n '1,300p' "$SHADOW/app/agents/incident_correlation.py"

echo
echo "===== RESPONSE SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/security_analysis_response.py"
