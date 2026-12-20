# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 3: Adding /ready
# Section: 3.1 How the DB Is Organized
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== ANALYSIS HISTORY CONNECTION ====="
sed -n '1,135p' app/services/analysis_history.py

echo
echo "===== API TOKEN CONNECTION ====="
sed -n '1,75p' app/services/api_tokens.py

echo
echo "===== DATABASE TABLE DEFINITIONS ====="
grep -nE 'CREATE TABLE|CREATE INDEX|CREATE UNIQUE INDEX' \
  app/services/analysis_history.py app/services/execution_gateway.py \
  app/services/api_tokens.py | head -70

echo
echo "===== EXISTING MAIN TEST STRUCTURE ====="
ls tests/test_*main* tests/test_*health* 2>/dev/null || true
