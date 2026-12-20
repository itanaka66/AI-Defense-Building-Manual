# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 2: Going Through the Real Orchestrator
# Section: 2.1 Processing Order and External Connections
# Run on: VM 230
# Script 1 of chapter 2 in this part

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
