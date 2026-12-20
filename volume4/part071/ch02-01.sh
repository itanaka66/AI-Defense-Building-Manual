# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 71 — Chapter 2: The Analysis Orchestration Agent
# Section: 2.1 Design
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager

echo "===== VM230: ORCHESTRATOR DESIGN DISCOVERY ====="

echo
echo "--- 1. Agent source files ---"
for f in \
  "$ROOT/app/agents/log_analysis.py" \
  "$ROOT/app/agents/threat_analysis.py" \
  "$ROOT/app/agents/incident_correlation.py"; do
  echo "### $f"
  sed -n '1,260p' "$f"
done

echo
echo "--- 2. Analysis schemas ---"
for f in \
  "$ROOT/app/schemas/analysis.py" \
  "$ROOT/app/schemas/analysis_proposal.py" \
  "$ROOT/app/schemas/security_event.py"; do
  echo "### $f"
  sed -n '1,280p' "$f"
done

echo
echo "--- 3. Existing orchestration / agent references ---"
grep -R -n -E \
  'Orchestrator|orchestrat|ThreatAnalysisAgent|IncidentCorrelationAgent|LogAnalysisAgent' \
  "$ROOT/app" --include='*.py' || true

echo
echo "--- 4. Existing tests inventory ---"
find "$ROOT/tests" -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort

echo
echo "--- 5. API call paths (source only) ---"
sed -n '1,260p' "$ROOT/app/api/analysis.py"
sed -n '1,300p' "$ROOT/app/api/wazuh.py"

echo
echo "ORCHESTRATOR_DESIGN_DISCOVERY_COMPLETE"
