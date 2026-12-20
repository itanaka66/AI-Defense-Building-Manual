# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 1: Building the Defense Decision into the Orchestration Agent
# Section: 1.1 Examining How the Orchestrator and the API Connect
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: DEFENSE POLICY INTEGRATION DISCOVERY ====="

echo
echo "--- 1. Security analysis orchestrator ---"
sed -n '1,280p' "$ROOT/app/agents/security_analysis_orchestrator.py"

echo
echo "--- 2. Defense policy agent public interface ---"
sed -n '1,280p' "$ROOT/app/agents/defense_policy.py"

echo
echo "--- 3. Analysis API ---"
sed -n '1,300p' "$ROOT/app/api/analysis.py"

echo
echo "--- 4. Wazuh API ---"
sed -n '1,320p' "$ROOT/app/api/wazuh.py"

echo
echo "--- 5. Existing action schema ---"
sed -n '1,300p' "$ROOT/app/schemas/action.py"

echo
echo "--- 6. Existing analysis result and action references ---"
grep -R -n -E \
  'SecurityAnalysisResult|SecurityAnalysisOrchestrator|ActionProposal|DefensePolicyAgent|create_analysis|analyze_wazuh_events' \
  "$ROOT/app" --include='*.py' || true

echo
echo "DEFENSE_POLICY_INTEGRATION_DISCOVERY_COMPLETE"
