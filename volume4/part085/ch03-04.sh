# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 85 — Chapter 3: Adding /ready
# Section: 3.2 Building and Testing It
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

# 1. Read-only DB diagnostics module
cat > app/services/readiness.py <<'PY'
import sqlite3
from pathlib import Path

from app.services.analysis_history import DB_PATH


REQUIRED_TABLES = frozenset({
    "analysis_runs",
    "analysis_evidence",
    "action_proposals",
    "action_approvals",
    "audit_logs",
    "api_tokens",
    "execution_records",
})


def check_database_readiness(db_path: Path = DB_PATH) -> bool:
    """Check required tables through a strictly read-only SQLite connection."""
    try:
        uri = f"{db_path.resolve().as_uri()}?mode=ro"
        conn = sqlite3.connect(uri, uri=True, timeout=2.0)
        try:
            conn.execute("PRAGMA query_only = ON")
            tables = {
                row[0]
                for row in conn.execute(
                    "SELECT name FROM sqlite_master WHERE type='table'"
                ).fetchall()
            }
            if not REQUIRED_TABLES.issubset(tables):
                return False
            conn.execute("SELECT 1").fetchone()
            return True
        finally:
            conn.close()
    except (sqlite3.Error, OSError, ValueError):
        return False
PY

# 2. /ready endpoint registration
./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/main.py")
source = path.read_text()

if "from fastapi import FastAPI, Request, HTTPException" not in source:
    source = source.replace(
        "from fastapi import FastAPI, Request",
        "from fastapi import FastAPI, Request, HTTPException",
        1,
    )

if "from app.services.readiness import check_database_readiness" not in source:
    source = source.replace(
        "from app.services.api_tokens import initialize_api_token_store",
        "from app.services.api_tokens import initialize_api_token_store\n"
        "from app.services.readiness import check_database_readiness",
        1,
    )

route = '''

@app.get("/ready")
async def readiness():
    if not check_database_readiness():
        raise HTTPException(
            status_code=503,
            detail="Service dependencies are not ready",
        )
    return {
        "status": "ready",
        "service": "ai-defense-manager",
        "version": settings.app_version,
    }
'''

if '@app.get("/ready")' not in source:
    if '@app.get("/health")' not in source:
        raise SystemExit("Health route anchor not found; no route added")
    source = source.rstrip() + route + "\n"

path.write_text(source)
PY

# 3. Readiness tests using temporary databases only
cat > tests/test_readiness.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path

from app.services.readiness import (
    REQUIRED_TABLES,
    check_database_readiness,
)


class TestDatabaseReadiness(unittest.TestCase):
    def test_missing_database_is_not_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "missing.db"
            self.assertFalse(check_database_readiness(path))
            self.assertFalse(path.exists())

    def test_missing_required_table_is_not_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "partial.db"
            with sqlite3.connect(path) as conn:
                conn.execute("CREATE TABLE analysis_runs (id INTEGER)")
            self.assertFalse(check_database_readiness(path))

    def test_all_required_tables_are_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "ready.db"
            with sqlite3.connect(path) as conn:
                for table in REQUIRED_TABLES:
                    conn.execute(f'CREATE TABLE "{table}" (id INTEGER)')
            self.assertTrue(check_database_readiness(path))


if __name__ == "__main__":
    unittest.main()
PY

# 4. Focused tests
echo "===== READINESS TESTS ====="
./venv/bin/python -m unittest -v tests.test_readiness
