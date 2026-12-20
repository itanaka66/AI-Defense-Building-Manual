# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 2: The History API
# Section: 2.1 Building and Testing It
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

cat >> app/services/dependency_history.py <<'PY'


def _read_only_connect(db_path: Path) -> sqlite3.Connection:
    """Open an existing database without permitting writes."""
    uri = Path(db_path).resolve().as_uri() + "?mode=ro"
    conn = sqlite3.connect(uri, uri=True, timeout=3.0)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA query_only = ON")
    return conn


def get_dependency_states(
    db_path: Path,
    dependency: str | None = None,
) -> list[dict]:
    if dependency is not None and dependency not in DEPENDENCY_NAMES:
        raise ValueError("Unknown dependency")

    with _read_only_connect(db_path) as conn:
        if dependency:
            rows = conn.execute(
                """
                SELECT dependency, health_status, consecutive_failures,
                       last_checked_at, last_code
                FROM dependency_monitor_state
                WHERE dependency = ?
                ORDER BY dependency
                """,
                (dependency,),
            ).fetchall()
        else:
            rows = conn.execute(
                """
                SELECT dependency, health_status, consecutive_failures,
                       last_checked_at, last_code
                FROM dependency_monitor_state
                ORDER BY dependency
                """
            ).fetchall()

    return [dict(row) for row in rows]


def get_dependency_history(
    db_path: Path,
    limit: int = 100,
    dependency: str | None = None,
) -> list[dict]:
    if not 1 <= limit <= 500:
        raise ValueError("limit must be between 1 and 500")
    if dependency is not None and dependency not in DEPENDENCY_NAMES:
        raise ValueError("Unknown dependency")

    with _read_only_connect(db_path) as conn:
        if dependency:
            rows = conn.execute(
                """
                SELECT id, checked_at, dependency, status, code, latency_ms
                FROM dependency_monitor_history
                WHERE dependency = ?
                ORDER BY id DESC
                LIMIT ?
                """,
                (dependency, limit),
            ).fetchall()
        else:
            rows = conn.execute(
                """
                SELECT id, checked_at, dependency, status, code, latency_ms
                FROM dependency_monitor_history
                ORDER BY id DESC
                LIMIT ?
                """,
                (limit,),
            ).fetchall()

    return [dict(row) for row in rows]
PY

cat > app/api/dependencies.py <<'PY'
import sqlite3

from fastapi import APIRouter, Depends, HTTPException, Query

from app.core.api_auth import require_scope
from app.services.analysis_history import DB_PATH
from app.services.dependency_history import (
    DEPENDENCY_NAMES,
    get_dependency_history,
    get_dependency_states,
)
from app.services.dependency_monitor import get_dependency_status

router = APIRouter(tags=["Dependencies"])


def _read_dependency(value: str | None) -> str | None:
    if value is not None and value not in DEPENDENCY_NAMES:
        raise HTTPException(status_code=400, detail="Unknown dependency")
    return value


@router.get(
    "/dependencies",
    dependencies=[Depends(require_scope("read"))],
)
async def dependency_status() -> dict:
    return await get_dependency_status()


@router.get(
    "/dependencies/state",
    dependencies=[Depends(require_scope("read"))],
)
async def dependency_states(
    dependency: str | None = Query(default=None),
) -> dict:
    name = _read_dependency(dependency)
    try:
        return {"states": get_dependency_states(DB_PATH, name)}
    except sqlite3.Error:
        raise HTTPException(
            status_code=503,
            detail="Dependency history is not available",
        )


@router.get(
    "/dependencies/history",
    dependencies=[Depends(require_scope("read"))],
)
async def dependency_history(
    limit: int = Query(default=100, ge=1, le=500),
    dependency: str | None = Query(default=None),
) -> dict:
    name = _read_dependency(dependency)
    try:
        return {
            "history": get_dependency_history(DB_PATH, limit, name)
        }
    except sqlite3.Error:
        raise HTTPException(
            status_code=503,
            detail="Dependency history is not available",
        )
PY

cat > tests/test_dependency_history_api.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from fastapi.testclient import TestClient

from app.main import app
from app.services.dependency_history import (
    initialize_dependency_history,
    record_dependency_check,
)


class TestDependencyHistoryAPI(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Do not enter TestClient context: production lifespan must not run.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-dependency-api-"
        )
        self.db_path = Path(self.temp_dir.name) / "history.db"
        initialize_dependency_history(self.db_path)

        with sqlite3.connect(self.db_path) as conn:
            conn.execute("""
                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL
                )
            """)

        results = {
            "database": {"status": "ok", "code": "ready", "latency_ms": 2},
            "ollama": {"status": "ok", "code": "reachable", "latency_ms": 3},
            "wazuh_relay": {
                "status": "ok",
                "code": "reachable",
                "latency_ms": 4,
            },
        }
        record_dependency_check(self.db_path, results)

        self.db_patch = patch(
            "app.api.dependencies.DB_PATH", self.db_path
        )
        self.db_patch.start()
        self.auth_patch = patch(
            "app.core.api_auth.verify_token", return_value=True
        )
        self.auth_patch.start()
        self.headers = {"Authorization": "Bearer test-token"}

    def tearDown(self):
        self.auth_patch.stop()
        self.db_patch.stop()
        self.temp_dir.cleanup()

    def test_state_requires_read_scope(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("scope denied"),
        ):
            response = self.client.get(
                "/api/v1/dependencies/state",
                headers=self.headers,
            )
        self.assertEqual(response.status_code, 403)

    def test_state_returns_records(self):
        response = self.client.get(
            "/api/v1/dependencies/state",
            headers=self.headers,
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()["states"]), 3)

    def test_history_can_filter_dependency(self):
        response = self.client.get(
            "/api/v1/dependencies/history?dependency=ollama&limit=10",
            headers=self.headers,
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()["history"]), 1)
        self.assertEqual(
            response.json()["history"][0]["dependency"], "ollama"
        )

    def test_unknown_dependency_is_rejected(self):
        response = self.client.get(
            "/api/v1/dependencies/state?dependency=unknown",
            headers=self.headers,
        )
        self.assertEqual(response.status_code, 400)

    def test_history_limit_is_bounded(self):
        response = self.client.get(
            "/api/v1/dependencies/history?limit=501",
            headers=self.headers,
        )
        self.assertEqual(response.status_code, 422)

    def test_missing_history_tables_return_503(self):
        empty_db = self.db_path.parent / "empty.db"
        with sqlite3.connect(empty_db):
            pass
        with patch("app.api.dependencies.DB_PATH", empty_db):
            response = self.client.get(
                "/api/v1/dependencies/history",
                headers=self.headers,
            )
        self.assertEqual(response.status_code, 503)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/dependency_history.py \
  app/api/dependencies.py \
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
echo "===== API SOURCE CHECK ====="
grep -n -E 'dependencies/(state|history)|require_scope|query_only' \
  app/api/dependencies.py app/services/dependency_history.py
