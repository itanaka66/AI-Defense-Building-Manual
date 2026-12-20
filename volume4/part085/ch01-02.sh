# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 1: The Current Implementation and Tests
# Section: 1.1 Reviewing the Implementation
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== ANALYSIS HISTORY: REMAINDER ====="
sed -n '130,340p' app/services/analysis_history.py

echo
echo "===== SECURITY ANALYSIS RESPONSE ====="
sed -n '1,260p' app/schemas/security_analysis_response.py

echo
echo "===== API TEST COVERAGE ====="
sed -n '1,280p' tests/test_security_analysis_api.py

echo
echo "===== HISTORY POLICY TEST REMAINDER ====="
sed -n '130,320p' tests/test_analysis_history_policy.py

echo
echo "===== RESPONSE / HISTORY REFERENCES ====="
rg -n 'SecurityAnalysisResponse|from_result|correlation|policy_decision|save_analysis' \
  app tests | head -100

echo
echo "===== INSPECTION COMPLETE ====="
