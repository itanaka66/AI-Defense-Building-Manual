set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== ORCHESTRATOR ====="
sed -n '1,300p' "$SHADOW/app/agents/security_analysis_orchestrator.py"

echo
echo "===== REPORT AGENT ====="
sed -n '1,260p' "$SHADOW/app/agents/security_report.py"

echo
echo "===== ANALYSIS API ROUTE REFERENCES ====="
grep -R -n -E 'SecurityAnalysisOrchestrator|analyze\(|save_analysis|fetch.*wazuh' \
  "$SHADOW/app/api" "$SHADOW/app/routers" 2>/dev/null |
  head -100 || true
