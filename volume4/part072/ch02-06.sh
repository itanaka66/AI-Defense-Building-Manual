# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 2: Examining the API and How History Is Saved
# Section: 2.3 Checking Compatibility
# Run on: VM 230
# Script 6 of chapter 2 in this part

set -euo pipefail
ROOT=/opt/ai-defense-manager

echo "===== 1. SECURITY ANALYSIS ORCHESTRATOR ====="
sed -n '1,260p' "$ROOT/app/agents/security_analysis_orchestrator.py"

echo
echo "===== 2. ANALYSIS API ====="
sed -n '1,240p' "$ROOT/app/api/analysis.py"

echo
echo "===== 3. WAZUH API ====="
sed -n '1,280p' "$ROOT/app/api/wazuh.py"

echo
echo "===== 4. REQUEST AND PROPOSAL SCHEMAS ====="
sed -n '1,240p' "$ROOT/app/schemas/analysis.py"
sed -n '1,240p' "$ROOT/app/schemas/analysis_proposal.py"
sed -n '1,180p' "$ROOT/app/schemas/wazuh.py"

echo
echo "===== 5. APPLICATION ROUTER AND AUTH SETUP ====="
sed -n '1,180p' "$ROOT/app/main.py"
sed -n '1,220p' "$ROOT/app/core/api_auth.py"

echo
echo "IMPLEMENTATION_COMPATIBILITY_DISCOVERY_COMPLETE"
