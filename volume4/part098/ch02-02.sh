# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 2: Going Through the Real Orchestrator
# Section: 2.1 Processing Order and External Connections
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -e

FILE=/var/tmp/ai-defense-manager-shadow/app/agents/security_analysis_orchestrator.py

echo "===== ORCHESTRATOR SOURCE ====="
sed -n '1,280p' "$FILE"

echo
echo "===== EXTERNAL CALLS IN AGENT PIPELINE ====="
grep -n -E 'await |httpx|requests|ollama|Wazuh|fetch_|save_|SecurityReportAgent|\.generate\(' \
  "$FILE" \
  /var/tmp/ai-defense-manager-shadow/app/agents/log_analysis.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/threat_analysis.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/incident_correlation.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/defense_policy.py \
  2>/dev/null || true
