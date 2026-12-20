# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 1: The History and Detection Module
# Section: 1.1 The Current Design
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY API ====="
sed -n '1,180p' app/api/dependencies.py

echo
echo "===== API AUTH / READ SCOPE ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== API ROUTER TEST PATTERNS ====="
grep -R -n -E 'TestClient|require_scope|dependency_overrides|tmp_path|DB_PATH' tests \
  --include='test_*.py' | head -60

echo
echo "===== DATABASE PATH PATCH PATTERNS ====="
grep -R -n -E 'patch.*DB_PATH|DB_PATH.*patch|sqlite3.connect|tempfile|tmp_path' tests \
  --include='test_*.py' | head -60

echo
echo "===== DEPENDENCY ROUTER REGISTRATION ====="
grep -n -E 'dependencies_router|include_router' app/main.py

echo
echo "===== INSPECTION COMPLETE ====="
