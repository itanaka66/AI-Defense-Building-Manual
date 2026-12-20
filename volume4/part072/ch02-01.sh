# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 72 — Chapter 2: Examining the API and How History Is Saved
# Section: 2.1 The API and the Shape of the Response
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: API INTEGRATION DISCOVERY ====="

echo
echo "--- 1. Analysis API ---"
sed -n '1,260p' "$ROOT/app/api/analysis.py"

echo
echo "--- 2. Wazuh API ---"
sed -n '1,300p' "$ROOT/app/api/wazuh.py"

echo
echo "--- 3. Analysis response schemas ---"
grep -R -n -E 'AIAnalysisProposal|SecurityAnalysisResult|response_model|ActionProposal' \
  "$ROOT/app/schemas" "$ROOT/app/api" --include='*.py' \
  | head -200

echo
echo "--- 4. Router registration ---"
grep -n -E 'include_router|analysis_router|wazuh_router' \
  "$ROOT/app/main.py"

echo
echo "--- 5. Analysis persistence call sites (source only) ---"
grep -R -n -E 'save_analysis|analyze_events\(' \
  "$ROOT/app" --include='*.py' \
  | head -200

echo
echo "API_INTEGRATION_DISCOVERY_COMPLETE"
