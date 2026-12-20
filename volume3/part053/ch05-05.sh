# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 5: Checking the LLM Output
# Section: 5.4 Checks to Decide the Fix
# Run on: VM 230
# Script 5 of chapter 5 in this part

echo "===== VM230: SANITIZER AND ACTION POLICY DESIGN AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Existing sanitizer ---"
nl -ba app/services/event_sanitizer.py

echo
echo "--- Recommended action definitions ---"
nl -ba app/schemas/analysis_proposal.py

echo
echo "--- Action schema and validation ---"
nl -ba app/schemas/action.py

echo
echo "--- Sanitizer usage throughout application ---"
grep -RInE \
  'sanitize_event_summary|RecommendedAction|requires_human_approval' \
  app --include='*.py' \
  | grep -v '__pycache__'

echo
echo "--- Test tooling inventory ---"
find . -maxdepth 3 -type f \
  \( -name 'pytest.ini' -o -name 'pyproject.toml' \
     -o -name 'conftest.py' -o -name 'test_*.py' \
     -o -name '*_test.py' \) \
  -print | sort

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
