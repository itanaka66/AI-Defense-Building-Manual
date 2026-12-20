# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 1: Checking the Current Design
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== ORCHESTRATOR ====="
sed -n '1,300p' app/agents/security_analysis_orchestrator.py

echo
echo "===== SECURITY RESPONSE SCHEMA ====="
sed -n '1,300p' app/schemas/security_analysis_response.py

echo
echo "===== ANALYSIS REQUEST SCHEMA ====="
sed -n '1,260p' app/schemas/analysis.py

echo
echo "===== PROPOSAL SCHEMA ====="
sed -n '1,260p' app/schemas/analysis_proposal.py

echo
echo "===== EVENT SANITIZER ====="
sed -n '1,240p' app/services/event_sanitizer.py

echo
echo "===== ORCHESTRATOR TESTS ====="
sed -n '1,300p' tests/test_security_analysis_orchestrator.py

echo
echo "===== RESPONSE/API TESTS ====="
sed -n '1,260p' tests/test_security_analysis_api.py
