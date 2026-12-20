# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 3: Adding /ready
# Section: 3.3 All Tests and an HTTP Check
# Run on: VM 230
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -p 'test_*.py' 2>&1 \
  | tail -30

echo
echo "===== HEALTH / READINESS HTTP TEST ====="
./venv/bin/python - <<'PY'
from fastapi.testclient import TestClient
from app.main import app

with TestClient(app) as client:
    for path in ("/health", "/ready"):
        response = client.get(path)
        print(f"{path}: HTTP {response.status_code}")
        print(response.json())
PY

echo
echo "===== VALIDATION COMPLETE ====="
