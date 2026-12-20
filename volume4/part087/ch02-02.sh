# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 2: The History API
# Section: 2.2 Fixing the Router prefix
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== MAIN ROUTER REGISTRATION ====="
sed -n '1,155p' app/main.py

echo
echo "===== EXISTING API TEST URLS ====="
grep -R -n --include='test_*.py' \
  -E 'client\.(get|post)\(' tests | head -35

echo
echo "===== DEPENDENCY ROUTER SOURCE ====="
sed -n '1,120p' app/api/dependencies.py

echo
echo "===== ROUTE PREFIX REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'include_router|APIRouter\(.*prefix|root_path|/api/v1' \
  app/main.py app/api | head -55

echo
echo "===== ROUTE INSPECTION COMPLETE ====="
