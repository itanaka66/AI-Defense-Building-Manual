# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 1: Reviewing the Execution Gateway
# Section: 1.2 The Person in Charge in the Recovery API
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. API AUTHENTICATION ====="
sed -n '1,260p' app/core/api_auth.py

echo
echo "===== 2. APPLICATION LIFESPAN ====="
sed -n '75,145p' app/main.py

echo
echo "===== 3. RECOVERY API TESTS ====="
sed -n '1,180p' tests/test_recovery_api.py

echo
echo "===== 4. EXECUTION ROUTER INVENTORY ====="
find app/api -maxdepth 2 -type f -name '*.py' -print
