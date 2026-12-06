cd /opt/ai-defense-manager || exit 1

echo "===== APPLICATION MODULES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | sort | head -100

echo
echo "===== TEST MODULES ====="
find tests -maxdepth 2 -type f -name 'test_*.py' \
  | sort | head -100

echo
echo "===== API ROUTES ====="
grep -RnhE '^[[:space:]]*@.*\.(get|post|put|patch|delete)' \
  app/api --include='*.py' 2>/dev/null | head -60

echo
echo "===== CLI / BACKGROUND SERVICES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | grep -E '/(cli|services)/' | sort | head -80

echo
echo "===== INVENTORY COMPLETE ====="
