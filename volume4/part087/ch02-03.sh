# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 2: The History API
# Section: 2.2 Fixing the Router prefix
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/api/dependencies.py")
source = path.read_text(encoding="utf-8")

old = 'router = APIRouter(tags=["Dependencies"])'
new = 'router = APIRouter(prefix="/api/v1", tags=["Dependencies"])'

if source.count(old) != 1:
    raise SystemExit("Expected router declaration not found exactly once")

path.write_text(source.replace(old, new), encoding="utf-8")
print("ROUTER_PREFIX_UPDATED")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/api/dependencies.py \
  app/services/dependency_history.py \
  tests/test_dependency_history_api.py

echo
echo "===== HISTORY SERVICE TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_history -v

echo
echo "===== HISTORY API TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_history_api -v

echo
echo "===== EXISTING DEPENDENCY API REGRESSION ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor tests.test_dependency_monitor_cli -v
