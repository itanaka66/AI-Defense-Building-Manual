# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 4: Routing the API Through the Orchestration Agent (Stage 2)
# Section: 4.1 Kinds of Errors
# Run on: VM 230
# Script 1 of chapter 4 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager

echo "===== AGENT ERROR TYPES ====="
grep -n -E 'class .*Error|raise .*Error' \
  "$ROOT/app/agents/threat_analysis.py" \
  "$ROOT/app/agents/incident_correlation.py" \
  "$ROOT/app/agents/defense_policy.py"

echo
echo "===== CORRELATION RESULT DEFINITIONS ====="
sed -n '1,240p' "$ROOT/app/agents/incident_correlation.py"

echo
echo "===== THREAT ANALYSIS ERROR HANDLING ====="
sed -n '1,200p' "$ROOT/app/agents/threat_analysis.py"

echo
echo "===== EXISTING API TEST CONVENTIONS ====="
find "$ROOT/tests" -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort
grep -R -n -E 'ASGITransport|AsyncClient|HTTPException|response_model|SecurityAnalysisOrchestrator' \
  "$ROOT/tests" --include='*.py' || true

echo "PHASE_2_COMPATIBILITY_CHECK_COMPLETE"
