# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 2: Checking the Test Environment
# Section: 2.1 Python and Test Tools
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== ISOLATED TEST ENVIRONMENT AUDIT ====="

APP="/opt/ai-defense-manager"
VENV="$APP/venv"

echo "--- Python and test runner ---"
"$VENV/bin/python" --version
"$VENV/bin/python" -m pytest --version 2>&1

echo
echo "--- Required module availability ---"
"$VENV/bin/python" - <<'PY'
import importlib.util

modules = [
    "pytest",
    "pydantic",
    "httpx",
    "fastapi",
    "app",
]

for name in modules:
    try:
        spec = importlib.util.find_spec(name)
        print(f"{name}={'AVAILABLE' if spec else 'NOT_FOUND'}")
    except Exception as exc:
        print(f"{name}=CHECK_ERROR:{type(exc).__name__}")
PY

echo
echo "--- Project test/config metadata ---"
for f in \
  "$APP/pyproject.toml" \
  "$APP/pytest.ini" \
  "$APP/setup.cfg" \
  "$APP/requirements.txt" \
  "$APP/requirements-dev.txt"
do
  if [ -f "$f" ]; then
    stat -c 'FOUND=%n SIZE=%s MODE=%a' "$f"
  else
    echo "NOT_FOUND=$f"
  fi
done

echo
echo "--- Backup integrity summary ---"
find /var/backups/ai-defense-manager/20261123-031115 \
  -type f -printf '%P %s bytes\n' | sort

echo
echo "APPLICATION_FILES_MODIFIED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
