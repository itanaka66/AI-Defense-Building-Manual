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
