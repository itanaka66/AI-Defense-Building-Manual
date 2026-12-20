# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 2: What Is Missing for Operations
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== APPLICATION ROUTER REGISTRATION ====="
grep -nE 'include_router|FastAPI\(|lifespan|middleware' app/main.py

echo
echo "===== API ENDPOINTS ====="
grep -RnhE '@router\.(get|post|put|patch|delete)\(' app/api \
  --include='*.py' | sort

echo
echo "===== MONITORING / NOTIFICATION IMPLEMENTATION ====="
grep -RilE 'prometheus|metrics|health|readiness|alert|notification|webhook|heartbeat' \
  app tests --include='*.py' | head -25

echo
echo "===== SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend --no-pager \
  | grep -E 'ai-defense|uvicorn' | head -25

echo
echo "===== PROJECT TOP LEVEL ====="
find . -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | sort
