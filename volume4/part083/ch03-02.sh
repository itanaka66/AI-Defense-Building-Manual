# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 3: Building the Watch CLI
# Section: 3.1 How the Existing CLIs and Tests Are Built
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. TIMEOUT DATABASE WRAPPER ====="
sed -n '640,825p' app/services/execution_gateway.py

echo
echo "===== 2. TIMEOUT FUNCTION RETURN VALUE ====="
sed -n '660,785p' app/services/execution_gateway.py

echo
echo "===== 3. EXISTING TIMEOUT TESTS ====="
grep -n -A35 -B8 "expire_stale_executions" tests/test_execution_gateway.py

echo
echo "===== 4. CLI PACKAGE ====="
ls -la app/cli
find app/cli -maxdepth 1 -type f -printf '%f\n' | sort

echo
echo "===== 5. PYTHON MODULE IMPORT CHECK ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.execution_gateway import (
    expire_stale_executions_from_database,
)
import inspect

print("IMPORT_OK")
print("SIGNATURE:", inspect.signature(
    expire_stale_executions_from_database
))
PY
