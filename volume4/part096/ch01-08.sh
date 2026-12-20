# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.2 Processing at Startup and External Connections
# Run on: VM 230
# Script 8 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== AI ANALYSIS SERVICE ====="
sed -n '1,280p' app/services/ai_analysis.py

echo
echo "===== ANALYSIS ORCHESTRATOR ====="
sed -n '1,300p' app/agents/security_analysis_orchestrator.py

echo
echo "===== OLLAMA / HTTP CLIENT CALL SITES ====="
grep -RInE 'ollama|AsyncClient|httpx\.|requests\.|urllib|urlopen|ClientSession' \
  app --include='*.py' 2>/dev/null | head -140

echo
echo "===== ANALYSIS TEST MOCKS ====="
grep -RInE 'patch.*ai_analysis|AsyncMock|MockTransport|respx|ollama|analyze_events' \
  tests/test_security_analysis_orchestrator.py \
  tests/test_security_analysis_api.py \
  tests --include='test_*.py' 2>/dev/null | head -100
