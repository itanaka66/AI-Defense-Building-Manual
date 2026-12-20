# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 2: What Is Missing for Operations
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== MAIN APPLICATION ====="
sed -n '1,180p' app/main.py

echo
echo "===== CONFIGURATION ====="
sed -n '1,200p' app/core/config.py

echo
echo "===== API AUTHENTICATION ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== ROUTE PATHS ====="
grep -RnE '@router\.(get|post|put|patch|delete)' app/api \
  --include='*.py' -A4 | head -100

echo
echo "===== HEALTH / READINESS REFERENCES ====="
grep -RniE 'health|readiness|liveness|startup|dependency check' \
  app tests --include='*.py' | head -60
