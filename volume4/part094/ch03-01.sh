# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 3: Confirming That the Report Is in the HTTP Response
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== API ROUTES ====="
grep -R -n -E 'SecurityAnalysisResponse|from_result|security_analysis|wazuh.*analy' \
  app/api app/routers app 2>/dev/null | head -100

echo
echo "===== RESPONSE SCHEMA ====="
sed -n '1,180p' app/schemas/security_analysis_response.py

echo
echo "===== ORCHESTRATOR ====="
sed -n '1,150p' app/agents/security_analysis_orchestrator.py

echo
echo "===== API TEST RESPONSE ASSERTIONS ====="
grep -n -A18 -B8 -E 'success_returns|policy_json|correlation' \
  tests/test_security_analysis_api.py tests/test_wazuh_api_edges.py | head -180
