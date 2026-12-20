# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 1: Building the Defense Decision into the Orchestration Agent
# Section: 1.1 Examining How the Orchestrator and the API Connect
# Run on: VM 230
# Script 2 of chapter 1 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: ORCHESTRATOR INTEGRATION TEST DISCOVERY ====="

echo
echo "--- 1. Existing orchestrator tests ---"
sed -n '1,360p' "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "--- 2. Threat analysis agent ---"
sed -n '1,280p' "$ROOT/app/agents/threat_analysis.py"

echo
echo "--- 3. Analysis proposal schema ---"
sed -n '1,300p' "$ROOT/app/schemas/analysis_proposal.py"

echo
echo "--- 4. Current orchestrator metadata ---"
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/agents/security_analysis_orchestrator.py" \
  "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "ORCHESTRATOR_INTEGRATION_TEST_DISCOVERY_COMPLETE"
