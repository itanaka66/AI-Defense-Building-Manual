# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 5: Checking the LLM Output
# Section: 5.3 Handler Bodies
# Run on: VM 230
# Script 4 of chapter 5 in this part

echo "===== VM230: ANALYSIS API HANDLER AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- app/api/analysis.py ---"
nl -ba app/api/analysis.py

echo
echo "--- app/api/wazuh.py ---"
nl -ba app/api/wazuh.py

echo
echo "--- API route configuration ---"
grep -RInE \
  'APIRouter|prefix=|response_model=|status_code=|dependencies=|include_in_schema' \
  app/api app/main.py

echo
echo "--- Authentication and authorization references ---"
grep -RInE \
  'HTTPBearer|OAuth2|APIKey|Depends\(|Security\(|authenticate|authorize|middleware|permission' \
  app --include='*.py' \
  | grep -v '__pycache__' || true

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
