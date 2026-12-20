# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 1: Checks and Copies Before the Change
# Section: 1.3 Where to Integrate, and Settings
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: AUTH CONFIGURATION AND CLI PRECHECK ====="

echo
echo "--- 1. Application settings ---"
sed -n '1,280p' app/core/config.py

echo
echo "--- 2. Existing directory permissions ---"
namei -l /opt/ai-defense-manager
namei -l /opt/ai-defense-manager/app
namei -l /usr/local/sbin

echo
echo "--- 3. Existing Python CLI conventions ---"
find app -maxdepth 2 -type d -printf '%M %u:%g %p\n' | sort

echo
echo "--- 4. FastAPI and Starlette test-client availability ---"
./venv/bin/python - <<'PY'
import importlib.util
import fastapi
import starlette
import httpx

print("FASTAPI_VERSION=", fastapi.__version__)
print("STARLETTE_VERSION=", starlette.__version__)
print("HTTPX_VERSION=", httpx.__version__)
print("STARLETTE_TESTCLIENT_AVAILABLE=",
      importlib.util.find_spec("starlette.testclient") is not None)
PY

echo
echo "--- 5. Root-only token storage destination precheck ---"
if [ -e /root/.local/share/ai-defense-manager/tokens ]; then
  stat -c '%A %U:%G %n' /root/.local/share/ai-defense-manager/tokens
else
  echo "TOKEN_DIRECTORY_NOT_CREATED"
fi

echo
echo "--- 6. Existing SQLite database mode ---"
./venv/bin/python - <<'PY'
import sqlite3
p = "/opt/ai-defense-manager/data/ai-defense.db"
c = sqlite3.connect(f"file:{p}?mode=ro", uri=True)
print("JOURNAL_MODE=", c.execute("PRAGMA journal_mode").fetchone()[0])
print("FOREIGN_KEYS_DEFAULT=", c.execute("PRAGMA foreign_keys").fetchone()[0])
c.close()
PY

echo
echo "SOURCE_FILES_CHANGED=NO"
echo "DATABASE_WRITTEN=NO"
echo "TOKEN_DIRECTORY_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
