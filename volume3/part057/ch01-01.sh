# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 1: Checks and Copies Before the Change
# Section: 1.1 Structure of the Existing DB
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: AUTH TOKEN STORAGE IMPLEMENTATION PRECHECK ====="

echo
echo "--- 1. Existing database initialization and connection code ---"
sed -n '1,300p' app/services/analysis_history.py

echo
echo "--- 2. SQLite schema (read-only, schema only) ---"
./venv/bin/python - <<'PY'
import sqlite3

path = "/opt/ai-defense-manager/data/ai-defense.db"
db = sqlite3.connect(f"file:{path}?mode=ro", uri=True)

for row in db.execute("""
    SELECT type, name, sql
    FROM sqlite_master
    WHERE type IN ('table', 'index', 'trigger')
    ORDER BY type, name
"""):
    kind, name, sql = row
    print(f"\n[{kind}] {name}")
    print(sql or "[SQL NOT AVAILABLE]")

db.close()
print("\nDATABASE_OPENED_READ_ONLY=YES")
PY

echo
echo "--- 3. Database file and directory metadata ---"
stat -c '%A %U:%G %s bytes %n' \
  data data/ai-defense.db

echo
echo "--- 4. SQLite usage throughout application ---"
grep -RniE \
'sqlite3\.connect|CREATE TABLE|CREATE INDEX|BEGIN|COMMIT|ROLLBACK|PRAGMA|row_factory' \
app --include='*.py' 2>/dev/null

echo
echo "--- 5. Dependency lock references ---"
grep -niE \
'^(fastapi|starlette|httpx|pydantic|pydantic-settings|uvicorn|pytest|pytest-asyncio|argon2|bcrypt|cryptography)([=<>!~; ]|$)' \
requirements.lock 2>/dev/null || true

echo
echo "--- 6. Python runtime and standard crypto support ---"
./venv/bin/python - <<'PY'
import sys
import sqlite3
import hashlib
import secrets
import hmac

print("PYTHON_VERSION=", sys.version.split()[0])
print("SQLITE_VERSION=", sqlite3.sqlite_version)
print("SHA256_AVAILABLE=", hashlib.sha256 is not None)
print("SECURE_TOKEN_GENERATOR_AVAILABLE=", callable(secrets.token_urlsafe))
print("CONSTANT_TIME_COMPARE_AVAILABLE=", callable(hmac.compare_digest))
PY

echo
echo "--- 7. Existing command-line entry points ---"
find . -maxdepth 3 -type f \
  ! -path './venv/*' \
  ! -path './.git/*' \
  \( -name '__main__.py' -o -name 'manage.py' -o -name '*cli*.py' \) \
  -printf '%p\n' | sort

echo
echo "--- 8. Current service state ---"
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState --no-pager

echo
echo "DATABASE_WRITTEN=NO"
echo "SOURCE_FILES_CHANGED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
