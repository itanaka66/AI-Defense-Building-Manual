echo "===== VM230: ROUTER FILE AND ENDPOINT INVENTORY ====="

cd /opt/ai-defense-manager

echo
echo "--- Router-related files ---"
find app -maxdepth 4 -type f \
  \( -name '*router*.py' -o -name '*route*.py' -o -name 'api.py' \) \
  -print | sort

echo
echo "--- Router registrations ---"
sed -n '1,180p' app/main.py

echo
echo "--- FastAPI endpoint decorators and handler definitions ---"
grep -RInE \
  '^[[:space:]]*@.*\.(get|post|put|patch|delete)|^[[:space:]]*(async[[:space:]]+)?def[[:space:]]+' \
  app/routers app/api app 2>/dev/null \
  | grep -v '__pycache__' \
  | head -200

echo
echo "--- Router directory listing ---"
ls -la app/routers app/api 2>/dev/null

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
