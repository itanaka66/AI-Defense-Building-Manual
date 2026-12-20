# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 4: Designing Authentication
# Section: 4.1 Where to Integrate
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API AUTHENTICATION IMPLEMENTATION PRECHECK ====="

echo
echo "--- 1. Main application structure ---"
sed -n '1,260p' app/main.py

echo
echo "--- 2. API route declarations ---"
grep -RniE \
'^[[:space:]]*(@router\.|router[[:space:]]*=|include_router|def |async def )' \
app/api app/main.py 2>/dev/null

echo
echo "--- 3. Authentication and security references ---"
grep -RniE \
'HTTPBearer|HTTPAuthorizationCredentials|OAuth2|APIKey|Depends|Security\(|middleware|exception_handler|status_code' \
app --include='*.py' 2>/dev/null

echo
echo "--- 4. API schema files ---"
find app/schemas -maxdepth 2 -type f -name '*.py' -printf '%p\n' | sort

echo
echo "--- 5. Test directory structure ---"
find . -maxdepth 3 -type f \
  \( -path './tests/*' -o -name 'conftest.py' \) \
  -printf '%p\n' | sort | head -200

echo
echo "--- 6. Existing API test references ---"
grep -RniE \
'/api/v1/analysis|/api/v1/wazuh|/health|TestClient|AsyncClient|Authorization|401|403' \
tests --include='*.py' 2>/dev/null | head -200

echo
echo "--- 7. Installed test dependencies ---"
./venv/bin/python -m pip show pytest pytest-asyncio httpx fastapi pydantic-settings 2>/dev/null \
  | grep -E '^(Name|Version):'

echo
echo "--- 8. Service status ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service -p MainPID -p ActiveState -p SubState --no-pager

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "TESTS_EXECUTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "WAZUH_RELAY_ACCESSED=NO"
