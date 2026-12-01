---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 87: Monitoring History and Detecting Failure and Recovery"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 87 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". The monitoring in Part 86 only reports the current state of the DB, Ollama and the Relay; there was no mechanism to keep past states or to detect consecutive failures and recoveries. Here we build one.

| Item | Details |
|---|---|
| History | new tables `dependency_monitor_history` (each result) and `dependency_monitor_state` (the current state) |
| Detection | `down` after two consecutive failures, `up` when it returns to normal |
| Audit log | one entry only when the state changes (not every time) |
| API | `/api/v1/dependencies/state` and others (`read` scope) |

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The History and Detection Module

## 1.1 The Current Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY MONITOR IMPLEMENTATION ====="
sed -n '1,240p' app/services/dependency_monitor.py
echo
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== AUDIT LOG IMPLEMENTATION ====="
grep -R -n -E 'audit_logs|write_audit|record_audit|audit_log' \
  app/services app/api | head -45

echo
echo "===== HISTORY AND FAILURE TRACKING ====="
grep -R -n -E 'consecutive|failure_count|recovery|transition|history|last_status' \
  app/services app/api | head -55

echo
echo "===== DATABASE TABLE SCHEMA (READ ONLY) ====="
./venv/bin/python - <<'PY'
import sqlite3
from app.services.analysis_history import DB_PATH

uri = DB_PATH.resolve().as_uri() + "?mode=ro"
conn = sqlite3.connect(uri, uri=True, timeout=2)
try:
    names = conn.execute(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
    ).fetchall()
    for (name,) in names:
        print(f"\n--- {name} ---")
        rows = conn.execute(
            "SELECT sql FROM sqlite_master WHERE type='table' AND name=?",
            (name,),
        ).fetchone()
        print(rows[0] if rows else "SCHEMA_UNAVAILABLE")
finally:
    conn.close()
PY

echo
echo "===== INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY MONITOR SERVICE ====="
sed -n '1,220p' app/services/dependency_monitor.py

echo
echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== DATABASE CONNECTION ====="
sed -n '1,155p' app/services/analysis_history.py

echo
echo "===== AUDIT LOG WRITER ====="
sed -n '240,310p' app/services/analysis_history.py

echo
echo "===== DEPENDENCY MONITOR TESTS ====="
sed -n '1,260p' tests/test_dependency_monitor.py
sed -n '1,200p' tests/test_dependency_monitor_cli.py

echo
echo "===== SOURCE INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY API ====="
sed -n '1,180p' app/api/dependencies.py

echo
echo "===== API AUTH / READ SCOPE ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== API ROUTER TEST PATTERNS ====="
grep -R -n -E 'TestClient|require_scope|dependency_overrides|tmp_path|DB_PATH' tests \
  --include='test_*.py' | head -60

echo
echo "===== DATABASE PATH PATCH PATTERNS ====="
grep -R -n -E 'patch.*DB_PATH|DB_PATH.*patch|sqlite3.connect|tempfile|tmp_path' tests \
  --include='test_*.py' | head -60

echo
echo "===== DEPENDENCY ROUTER REGISTRATION ====="
grep -n -E 'dependencies_router|include_router' app/main.py

echo
echo "===== INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY MONITOR SERVICE UNIT ====="
systemctl cat ai-defense-dependency-monitor.service --no-pager

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl status ai-defense-dependency-monitor.timer --no-pager -l | head -15

echo
echo "===== DEPENDENCY MONITOR CLI REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'get_dependency_status|dependency_monitor' \
  app tests /etc/systemd/system/ai-defense-dependency-monitor.service \
  2>/dev/null | head -35

echo
echo "===== CONFIGURATION DATABASE REFERENCES ====="
grep -n -E 'DB_PATH|DATABASE|dependency|audit' \
  app/core/config.py app/services/analysis_history.py

echo
echo "===== INSPECTION COMPLETE ====="
```

`audit_logs` is meant for the history of operations, and it is not suitable for keeping large numbers of monitoring results every time. We create dedicated tables.

## 1.2 Building and Testing It

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== GIT WORKTREE ====="
git status --short 2>/dev/null || echo "GIT_STATUS_UNAVAILABLE"

echo
echo "===== API DEPENDENCY TESTS ====="
sed -n '1,240p' tests/test_wazuh_api_edges.py

echo
echo "===== API TOKEN TEST DB SETUP ====="
sed -n '1,100p' tests/test_api_tokens.py

echo
echo "===== PROJECT TEST CONFIG ====="
ls -1 pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null

echo
echo "===== DATABASE FILE ACCESS MODE ====="
stat -c 'mode=%a owner=%U group=%G size=%s' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== PREPARATION CHECK COMPLETE ====="
```

The monitoring service makes the DB file itself `ReadOnlyPaths`, so as things stand it cannot write the history. First we create an independent module, `app/services/dependency_history.py`, that can be checked using only a test DB. The DB path is a required argument so that the production DB is not used by mistake.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

mkdir -p app/services tests

cat > app/services/dependency_history.py <<'PY'
"""Isolated dependency monitoring history and state persistence."""

import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from typing import Mapping


DEPENDENCY_NAMES = frozenset({"database", "ollama", "wazuh_relay"})
DEFAULT_FAILURE_THRESHOLD = 2


SCHEMA = """
CREATE TABLE IF NOT EXISTS dependency_monitor_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    checked_at TEXT NOT NULL,
    dependency TEXT NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('ok', 'unavailable')),
    code TEXT NOT NULL,
    latency_ms INTEGER NOT NULL CHECK(latency_ms >= 0)
);

CREATE INDEX IF NOT EXISTS idx_dependency_history_checked_at
ON dependency_monitor_history(checked_at);

CREATE INDEX IF NOT EXISTS idx_dependency_history_name_time
ON dependency_monitor_history(dependency, checked_at);

CREATE TABLE IF NOT EXISTS dependency_monitor_state (
    dependency TEXT PRIMARY KEY,
    health_status TEXT NOT NULL
        CHECK(health_status IN ('unknown', 'up', 'down')),
    consecutive_failures INTEGER NOT NULL DEFAULT 0
        CHECK(consecutive_failures >= 0),
    last_checked_at TEXT NOT NULL,
    last_code TEXT NOT NULL
);
"""


def _connect(db_path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(str(db_path), timeout=5.0)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA busy_timeout = 5000")
    return conn


def initialize_dependency_history(db_path: Path) -> None:
    """Create the feature schema at an explicitly supplied database path."""
    path = Path(db_path)
    path.parent.mkdir(parents=True, exist_ok=True)

    with _connect(path) as conn:
        conn.executescript(SCHEMA)


def record_dependency_check(
    db_path: Path,
    dependencies: Mapping[str, Mapping],
    failure_threshold: int = DEFAULT_FAILURE_THRESHOLD,
    checked_at: str | None = None,
) -> dict:
    """Persist one monitoring pass and update state atomically."""
    if failure_threshold < 1:
        raise ValueError("failure_threshold must be at least 1")

    if set(dependencies) != DEPENDENCY_NAMES:
        raise ValueError("Unexpected dependency set")

    for name, item in dependencies.items():
        if item.get("status") not in {"ok", "unavailable"}:
            raise ValueError(f"Invalid status for {name}")
        if not isinstance(item.get("code"), str) or not item["code"]:
            raise ValueError(f"Invalid code for {name}")
        latency = item.get("latency_ms")
        if not isinstance(latency, int) or latency < 0:
            raise ValueError(f"Invalid latency for {name}")

    timestamp = checked_at or datetime.now(timezone.utc).isoformat()
    transitions = []

    with _connect(Path(db_path)) as conn:
        for name in sorted(DEPENDENCY_NAMES):
            item = dependencies[name]
            previous = conn.execute(
                """
                SELECT health_status, consecutive_failures
                FROM dependency_monitor_state
                WHERE dependency = ?
                """,
                (name,),
            ).fetchone()

            old_status = previous["health_status"] if previous else "unknown"
            old_failures = previous["consecutive_failures"] if previous else 0

            if item["status"] == "ok":
                new_failures = 0
                new_status = "up"
            else:
                new_failures = old_failures + 1
                new_status = (
                    "down"
                    if new_failures >= failure_threshold
                    else old_status
                )

            conn.execute(
                """
                INSERT INTO dependency_monitor_history
                    (checked_at, dependency, status, code, latency_ms)
                VALUES (?, ?, ?, ?, ?)
                """,
                (
                    timestamp,
                    name,
                    item["status"],
                    item["code"],
                    item["latency_ms"],
                ),
            )

            conn.execute(
                """
                INSERT INTO dependency_monitor_state
                    (dependency, health_status, consecutive_failures,
                     last_checked_at, last_code)
                VALUES (?, ?, ?, ?, ?)
                ON CONFLICT(dependency) DO UPDATE SET
                    health_status = excluded.health_status,
                    consecutive_failures = excluded.consecutive_failures,
                    last_checked_at = excluded.last_checked_at,
                    last_code = excluded.last_code
                """,
                (name, new_status, new_failures, timestamp, item["code"]),
            )

            if old_status != "unknown" and old_status != new_status:
                transition = {
                    "dependency": name,
                    "from": old_status,
                    "to": new_status,
                }
                transitions.append(transition)

                conn.execute(
                    """
                    INSERT INTO audit_logs
                        (occurred_at, actor, action, target_type, target_id)
                    VALUES (?, 'dependency-monitor', ?, 'dependency', ?)
                    """,
                    (
                        timestamp,
                        "dependency_" + new_status,
                        name,
                    ),
                )

    return {
        "checked_at": timestamp,
        "transitions": transitions,
    }
PY

cat > tests/test_dependency_history.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path

from app.services.dependency_history import (
    initialize_dependency_history,
    record_dependency_check,
)


class TestDependencyHistory(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-dependency-history-"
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

    def tearDown(self):
        self.temp_dir.cleanup()

    def results(self, ollama="ok"):
        return {
            "database": {
                "status": "ok",
                "code": "ready",
                "latency_ms": 2,
            },
            "ollama": {
                "status": ollama,
                "code": "reachable" if ollama == "ok" else "timeout",
                "latency_ms": 10,
            },
            "wazuh_relay": {
                "status": "ok",
                "code": "reachable",
                "latency_ms": 3,
            },
        }

    def state(self, name):
        with sqlite3.connect(self.db_path) as conn:
            return conn.execute(
                """
                SELECT health_status, consecutive_failures
                FROM dependency_monitor_state
                WHERE dependency = ?
                """,
                (name,),
            ).fetchone()

    def test_first_success_sets_up(self):
        record_dependency_check(
            self.db_path, self.results(), checked_at="2026-01-01T00:00:00Z"
        )
        self.assertEqual(self.state("ollama"), ("up", 0))

    def test_one_failure_does_not_mark_down(self):
        record_dependency_check(self.db_path, self.results())
        result = record_dependency_check(
            self.db_path, self.results("unavailable")
        )
        self.assertEqual(self.state("ollama"), ("up", 1))
        self.assertEqual(result["transitions"], [])

    def test_two_failures_mark_down_and_audit_transition(self):
        record_dependency_check(self.db_path, self.results())
        record_dependency_check(self.db_path, self.results("unavailable"))
        result = record_dependency_check(
            self.db_path, self.results("unavailable")
        )

        self.assertEqual(self.state("ollama"), ("down", 2))
        self.assertEqual(
            result["transitions"],
            [{"dependency": "ollama", "from": "up", "to": "down"}],
        )

        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]
        self.assertEqual(count, 1)

    def test_recovery_resets_failure_count_and_audits(self):
        record_dependency_check(self.db_path, self.results())
        record_dependency_check(
            self.db_path, self.results("unavailable")
        )
        record_dependency_check(
            self.db_path, self.results("unavailable")
        )
        result = record_dependency_check(self.db_path, self.results())

        self.assertEqual(self.state("ollama"), ("up", 0))
        self.assertEqual(
            result["transitions"],
            [{"dependency": "ollama", "from": "down", "to": "up"}],
        )

        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]
        self.assertEqual(count, 2)

    def test_every_check_is_recorded(self):
        record_dependency_check(self.db_path, self.results())
        record_dependency_check(self.db_path, self.results())

        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM dependency_monitor_history"
            ).fetchone()[0]
        self.assertEqual(count, 6)

    def test_invalid_dependency_set_is_rejected(self):
        with self.assertRaises(ValueError):
            record_dependency_check(self.db_path, {"ollama": {}})

    def test_invalid_threshold_is_rejected(self):
        with self.assertRaises(ValueError):
            record_dependency_check(
                self.db_path, self.results(), failure_threshold=0
            )


if __name__ == "__main__":
    unittest.main()
PY

echo "===== NEW FILES ====="
ls -l app/services/dependency_history.py tests/test_dependency_history.py

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/dependency_history.py tests/test_dependency_history.py

echo
echo "===== NEW MODULE TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_history -v

echo
echo "===== PRODUCTION DATABASE UNTOUCHED ====="
echo "No production DB path was supplied to the new module."
```

The 7 tests for saving history, detecting failure after consecutive failures, detecting recovery, and recording the audit log only when the state changes passed.

# Chapter 2: The History API

## 2.1 Building and Testing It

We leave the existing `/api/v1/dependencies` as it is and add APIs for viewing the history.

> **Run on: VM 230**

```bash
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
```

All 6 became `404`.

## 2.2 Fixing the Router prefix

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== MAIN ROUTER REGISTRATION ====="
sed -n '1,155p' app/main.py

echo
echo "===== EXISTING API TEST URLS ====="
grep -R -n --include='test_*.py' \
  -E 'client\.(get|post)\(' tests | head -35

echo
echo "===== DEPENDENCY ROUTER SOURCE ====="
sed -n '1,120p' app/api/dependencies.py

echo
echo "===== ROUTE PREFIX REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'include_router|APIRouter\(.*prefix|root_path|/api/v1' \
  app/main.py app/api | head -55

echo
echo "===== ROUTE INSPECTION COMPLETE ====="
```

The existing APIs set `/api/v1` as the router's `prefix`, but the new `dependencies.py` had no prefix. The actual URL became `/dependencies/state`, so `/api/v1/dependencies/state`, which the tests call, returned `404`.

> **Run on: VM 230**

```bash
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
```

20 tests passed: 7 for the history service, 6 for the history API and 7 for the existing monitoring and CLI.

# Chapter 3: Keeping History from the Monitoring CLI

## 3.1 Integration Tests

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/dependency_history.py")
source = path.read_text(encoding="utf-8")

old = '            if old_status != "unknown" and old_status != new_status:\n'
new = '''            is_incident_transition = (
                new_status == "down" and old_status != "down"
            ) or (
                old_status == "down" and new_status == "up"
            )
            if is_incident_transition:
'''
if source.count(old) != 1:
    raise SystemExit("Expected transition condition not found exactly once")

path.write_text(source.replace(old, new), encoding="utf-8")

path = Path("app/cli/dependency_monitor.py")
source = path.read_text(encoding="utf-8")

source = source.replace(
    "from app.services.dependency_monitor import get_dependency_status\n",
    "from app.services.dependency_monitor import get_dependency_status\n"
    "from app.services.dependency_history import record_dependency_check\n"
    "from pathlib import Path\n",
)

needle = '''def run_monitor() -> dict:
    return asyncio.run(get_dependency_status())


'''
replacement = '''def run_monitor() -> dict:
    return asyncio.run(get_dependency_status())


def run_monitor_with_history(db_path: Path) -> dict:
    """Run checks and persist them only to the explicitly supplied DB."""
    result = run_monitor()
    dependencies = result.get("dependencies")

    if not isinstance(dependencies, dict):
        raise TypeError("Invalid dependency result")

    history_result = record_dependency_check(db_path, dependencies)
    return {
        **result,
        "history": history_result,
    }


'''
if source.count(needle) != 1:
    raise SystemExit("Expected run_monitor function not found exactly once")

path.write_text(source.replace(needle, replacement), encoding="utf-8")
PY

cat > tests/test_dependency_monitor_history_integration.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.cli import dependency_monitor
from app.services.dependency_history import initialize_dependency_history


class TestDependencyMonitorHistoryIntegration(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-monitor-integration-"
        )
        self.db_path = Path(self.temp_dir.name) / "monitor.db"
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

        self.healthy = {
            "database": {
                "status": "ok", "code": "ready", "latency_ms": 2
            },
            "ollama": {
                "status": "ok", "code": "reachable", "latency_ms": 3
            },
            "wazuh_relay": {
                "status": "ok", "code": "reachable", "latency_ms": 4
            },
        }
        self.failed = {
            **self.healthy,
            "ollama": {
                "status": "unavailable",
                "code": "timeout",
                "latency_ms": 3000,
            },
        }

    def tearDown(self):
        self.temp_dir.cleanup()

    def run_with(self, dependencies):
        with patch.object(
            dependency_monitor,
            "run_monitor",
            return_value={
                "status": (
                    "ok"
                    if all(x["status"] == "ok" for x in dependencies.values())
                    else "degraded"
                ),
                "dependencies": dependencies,
            },
        ):
            return dependency_monitor.run_monitor_with_history(
                self.db_path
            )

    def test_monitor_result_is_saved(self):
        result = self.run_with(self.healthy)
        self.assertEqual(result["status"], "ok")
        self.assertEqual(
            len(result["history"]["transitions"]), 0
        )
        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM dependency_monitor_history"
            ).fetchone()[0]
        self.assertEqual(count, 3)

    def test_consecutive_failures_and_recovery_are_recorded(self):
        self.run_with(self.healthy)
        self.run_with(self.failed)
        down = self.run_with(self.failed)
        self.assertEqual(
            down["history"]["transitions"],
            [{"dependency": "ollama", "from": "up", "to": "down"}],
        )

        recovered = self.run_with(self.healthy)
        self.assertEqual(
            recovered["history"]["transitions"],
            [{"dependency": "ollama", "from": "down", "to": "up"}],
        )

        with sqlite3.connect(self.db_path) as conn:
            audit_count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]
            history_count = conn.execute(
                "SELECT COUNT(*) FROM dependency_monitor_history"
            ).fetchone()[0]
        self.assertEqual(audit_count, 2)
        self.assertEqual(history_count, 12)

    def test_initial_repeated_failure_is_audited(self):
        self.run_with(self.failed)
        result = self.run_with(self.failed)
        self.assertEqual(
            result["history"]["transitions"],
            [{"dependency": "ollama", "from": "unknown", "to": "down"}],
        )
        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]
        self.assertEqual(count, 1)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/dependency_history.py \
  app/cli/dependency_monitor.py \
  tests/test_dependency_monitor_history_integration.py

echo
echo "===== HISTORY INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_history_integration -v

echo
echo "===== EXISTING MONITOR REGRESSION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_history \
  tests.test_dependency_history_api -v
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1 \
  | tail -45

echo
echo "===== DEPENDENCY MONITOR CLI SOURCE ====="
sed -n '1,220p' app/cli/dependency_monitor.py

echo
echo "===== HISTORY INTEGRATION REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'run_monitor_with_history|record_dependency_check|initialize_dependency_history' \
  app tests | head -35

echo
echo "===== CHECK COMPLETE ====="
```

The 3 integration tests passed, confirming that two consecutive failures give `down`, recovery gives `up`, and one audit log entry is kept at each change. All 233 pass. However, the `main()` run by the systemd timer still calls the read-only `run_monitor()`.

## 3.2 Adding --history-db

| Option | Behavior |
|---|---|
| No argument | read-only as before |
| `--history-db` | keeps history only in the specified DB |

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/dependency_monitor.py")
source = path.read_text(encoding="utf-8")

old = '''    parser.add_argument(
        "'''
if old in source:
    raise SystemExit("Unexpected existing positional argument")

old = '''    parser.parse_args(argv)

    try:
        result = run_monitor()
'''
new = '''    parser.add_argument(
        "--history-db",
        type=Path,
        default=None,
        help="Explicit SQLite database path for dependency history writes",
    )
    args = parser.parse_args(argv)

    try:
        if args.history_db is not None:
            result = run_monitor_with_history(args.history_db)
        else:
            result = run_monitor()
'''
if source.count(old) != 1:
    raise SystemExit("CLI parse/run block not found exactly once")

path.write_text(source.replace(old, new), encoding="utf-8")

path = Path("tests/test_dependency_monitor_cli.py")
source = path.read_text(encoding="utf-8")

insert = '''
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    @patch("app.cli.dependency_monitor.run_monitor")
    def test_history_db_option_uses_history_path(
        self, monitor, history_monitor
    ):
        monitor.return_value = self.healthy
        history_monitor.return_value = self.healthy
        self.assertEqual(
            dependency_monitor.main(["--history-db", "/tmp/test-history.db"]),
            0,
        )
        history_monitor.assert_called_once()
        monitor.assert_not_called()

    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    @patch("app.cli.dependency_monitor.run_monitor")
    def test_default_mode_does_not_write_history(
        self, monitor, history_monitor
    ):
        monitor.return_value = self.healthy
        self.assertEqual(dependency_monitor.main([]), 0)
        monitor.assert_called_once_with()
        history_monitor.assert_not_called()

    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_history_write_failure_returns_one(self, history_monitor):
        history_monitor.side_effect = RuntimeError("database failure")
        self.assertEqual(
            dependency_monitor.main(["--history-db", "/tmp/test-history.db"]),
            1,
        )
'''
marker = '\\n\\nif __name__ == "__main__":'
if source.count(marker) != 1:
    raise SystemExit("Test insertion point not found exactly once")

path.write_text(source.replace(marker, insert + marker), encoding="utf-8")
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/cli/dependency_monitor.py \
  tests/test_dependency_monitor_cli.py

echo
echo "===== CLI TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_cli -v

echo
echo "===== DEFAULT COMMAND HELP ====="
/opt/ai-defense-manager/venv/bin/python -m app.cli.dependency_monitor --help

echo
echo "===== SYSTEMD COMMAND (READ ONLY) ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager
```

> **Caution:** This script changes only the CLI itself (`--history-db`); the 3 tests meant for the test file are not added. They are added in the next step.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/dependency_monitor.py")
source = path.read_text(encoding="utf-8")
source = source.replace(
    '"""Read-only external dependency monitoring CLI."""',
    '"""External dependency monitoring CLI with opt-in history persistence."""',
)
path.write_text(source, encoding="utf-8")

path = Path("tests/test_dependency_monitor_cli.py")
source = path.read_text(encoding="utf-8")

if "test_history_db_option_uses_history_path" in source:
    raise SystemExit("History CLI tests already exist; refusing duplicate insertion")

insert = '''
    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_history_db_option_uses_history_path(
        self, history_monitor, monitor
    ):
        from pathlib import Path

        history_monitor.return_value = self.healthy
        self.assertEqual(
            dependency_monitor.main(["--history-db", "/tmp/test-history.db"]),
            0,
        )
        history_monitor.assert_called_once_with(
            Path("/tmp/test-history.db")
        )
        monitor.assert_not_called()

    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_default_mode_does_not_write_history(
        self, history_monitor, monitor
    ):
        monitor.return_value = self.healthy
        self.assertEqual(dependency_monitor.main([]), 0)
        monitor.assert_called_once_with()
        history_monitor.assert_not_called()

    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_history_write_failure_returns_one(self, history_monitor):
        history_monitor.side_effect = RuntimeError("database failure")
        self.assertEqual(
            dependency_monitor.main(["--history-db", "/tmp/test-history.db"]),
            1,
        )
'''

marker = '\n\nif __name__ == "__main__":'
if source.count(marker) != 1:
    raise SystemExit("Test insertion point not found exactly once")

path.write_text(source.replace(marker, insert + marker), encoding="utf-8")
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/cli/dependency_monitor.py \
  tests/test_dependency_monitor_cli.py

echo
echo "===== CLI TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_cli -v

echo
echo "===== TEST COUNT ====="
grep -c '    def test_' tests/test_dependency_monitor_cli.py
```

The 7 CLI tests passed.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1 \
  | tail -35

echo
echo "===== DATABASE FILE METADATA ====="
stat -c 'path=%n size=%s mode=%a owner=%U:%G mtime=%y' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== HISTORY TABLES (READ ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

path = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = path.resolve().as_uri() + "?mode=ro"
with sqlite3.connect(uri, uri=True, timeout=2) as conn:
    conn.execute("PRAGMA query_only=ON")
    names = {
        row[0]
        for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
for name in ("dependency_monitor_history", "dependency_monitor_state"):
    print(f"{name}: {'PRESENT' if name in names else 'NOT_PRESENT'}")
PY

echo
echo "===== TIMER / SERVICE CONFIGURATION ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl show ai-defense-dependency-monitor.service -p ExecStart -p ReadWritePaths -p ReadOnlyPaths --no-pager

echo
echo "===== CHECK COMPLETE ====="
```

All 236 passed; the production DB is unchanged and the history tables have not been created yet. The timer's `ExecStart` has no `--history-db` either.

# Chapter 4: Putting It into Production

## 4.1 Compatibility with the Production Schema

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== PRODUCTION AUDIT LOG SCHEMA (READ ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = db.resolve().as_uri() + "?mode=ro"

with sqlite3.connect(uri, uri=True) as conn:
    conn.execute("PRAGMA query_only=ON")
    for table in ("audit_logs", "dependency_monitor_history",
                  "dependency_monitor_state"):
        print(f"\n[{table}]")
        rows = conn.execute(
            f"PRAGMA table_info({table})"
        ).fetchall()
        if not rows:
            print("NOT_PRESENT")
        for row in rows:
            print(f"{row[1]}: {row[2]} "
                  f"notnull={row[3]} pk={row[5]}")
PY

echo
echo "===== HISTORY AUDIT INSERT IMPLEMENTATION ====="
grep -n -A24 -B12 'dependency_up\|dependency_down\|INSERT INTO audit_logs' \
  app/services/dependency_history.py

echo
echo "===== HISTORY SCHEMA / VALIDATION ====="
grep -n -A18 -B5 'CREATE TABLE\|def initialize_dependency_history\|def record_dependency_check' \
  app/services/dependency_history.py

echo
echo "===== INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== PRODUCTION-SCHEMA COMPATIBILITY TEST ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path

from app.services.dependency_history import (
    initialize_dependency_history,
    record_dependency_check,
    get_dependency_states,
    get_dependency_history,
)

healthy = {
    name: {"status": "ok", "code": "reachable", "latency_ms": 10}
    for name in ("database", "ollama", "wazuh_relay")
}
failed = {
    **healthy,
    "ollama": {
        "status": "unavailable",
        "code": "timeout",
        "latency_ms": 3000,
    },
}

with tempfile.TemporaryDirectory(prefix="dependency-history-") as tmp:
    db = Path(tmp) / "compat.db"

    with sqlite3.connect(db) as conn:
        conn.execute("""
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL,
                reason TEXT
            )
        """)

    initialize_dependency_history(db)

    first = record_dependency_check(
        db, failed, checked_at="2026-11-27T12:00:00Z"
    )
    second = record_dependency_check(
        db, failed, checked_at="2026-11-27T12:05:00Z"
    )
    third = record_dependency_check(
        db, healthy, checked_at="2026-11-27T12:10:00Z"
    )

    states = get_dependency_states(db)
    history = get_dependency_history(db, limit=20)

    with sqlite3.connect(db) as conn:
        audit = conn.execute("""
            SELECT action, target_type, target_id
            FROM audit_logs ORDER BY audit_id
        """).fetchall()

    print("FIRST_TRANSITIONS:", first["transitions"])
    print("SECOND_TRANSITIONS:", second["transitions"])
    print("RECOVERY_TRANSITIONS:", third["transitions"])
    print("OLLAMA_FINAL_STATE:", next(
        row for row in states if row["dependency"] == "ollama"
    ))
    print("HISTORY_ROWS:", len(history))
    print("AUDIT_ROWS:", audit)

    assert len(history) == 9
    assert len(audit) == 2
    assert audit[0] == ("dependency_down", "dependency", "ollama")
    assert audit[1] == ("dependency_up", "dependency", "ollama")
    assert next(
        row for row in states if row["dependency"] == "ollama"
    )["health_status"] == "up"

print("RESULT: PASS")
PY

echo
echo "===== TEST COMPLETE ====="
```

| Item checked | Result |
|---|---|
| First failure | stays `unknown` |
| Second consecutive failure | `down` |
| Recovery | `down → up` |
| History | 9 rows |
| Audit log | 2 entries, for the failure and the recovery |

It also matched the production `audit_logs` schema (`reason` allows NULL).

## 4.2 Adding the Tables to the Production DB

We add the two history tables and the related indexes. Existing records are not changed, and at this stage history saving by the timer is not enabled yet.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

from app.services.dependency_history import initialize_dependency_history

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
if not db.is_file():
    raise SystemExit("ABORT: production database not found")

uri = db.resolve().as_uri() + "?mode=ro"
with sqlite3.connect(uri, uri=True) as conn:
    conn.execute("PRAGMA query_only=ON")
    existing = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    audit_before = conn.execute(
        "SELECT COUNT(*) FROM audit_logs"
    ).fetchone()[0]

required = {
    "dependency_monitor_history",
    "dependency_monitor_state",
}
if existing & required:
    raise SystemExit(
        "ABORT: one or more dependency history tables already exist"
    )

initialize_dependency_history(db)

with sqlite3.connect(uri, uri=True) as conn:
    conn.execute("PRAGMA query_only=ON")
    tables = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    indexes = [
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master "
            "WHERE type='index' AND name LIKE 'idx_dependency_history_%'"
        )
    ]
    audit_after = conn.execute(
        "SELECT COUNT(*) FROM audit_logs"
    ).fetchone()[0]

missing = required - tables
if missing:
    raise SystemExit(f"VERIFY FAILED: missing tables {sorted(missing)}")
if audit_before != audit_after:
    raise SystemExit("VERIFY FAILED: audit log row count changed")

print("SCHEMA_INITIALIZATION=SUCCESS")
print("TABLES:", ", ".join(sorted(required)))
print("INDEXES:", ", ".join(sorted(indexes)))
print("AUDIT_ROWS_BEFORE:", audit_before)
print("AUDIT_ROWS_AFTER:", audit_after)
print("EXISTING_DATA_MODIFIED: NO")
PY

echo
echo "===== DATABASE METADATA ====="
stat -c 'size=%s mode=%a owner=%U:%G mtime=%y' \
  /opt/ai-defense-manager/data/ai-defense.db
```

The two tables and two indexes were created, the existing audit log stayed at 4 entries, and the DB was 122,880 bytes, `ai-defense:ai-defense`, `600`.

## 4.3 Keeping History from the Timer

> **Run on: VM 230**

```bash
echo "===== MONITOR SERVICE ====="
systemctl cat ai-defense-dependency-monitor.service

echo
echo "===== TIMER CONFIGURATION ====="
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== DATABASE DIRECTORY PERMISSIONS ====="
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== SERVICE USER WRITE ACCESS PROBE ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
from pathlib import Path

directory = Path("/opt/ai-defense-manager/data")
database = directory / "ai-defense.db"

print("DB_READABLE:", os.access(database, os.R_OK))
print("DB_WRITABLE:", os.access(database, os.W_OK))
print("DIRECTORY_WRITABLE:", os.access(directory, os.W_OK))
print("DIRECTORY_SEARCHABLE:", os.access(directory, os.X_OK))
PY

echo
echo "===== CURRENT TIMER STATE ====="
systemctl is-active ai-defense-dependency-monitor.timer
```

We confirmed that the `ai-defense` user can read and write the DB. In a drop-in for the monitoring service, we add `--history-db` to `ExecStart` and remove `ReadOnlyPaths` (Part 86) to allow writes to the DB directory.

> **Run on: VM 230**

```bash
set -e

DROPIN_DIR=/etc/systemd/system/ai-defense-dependency-monitor.service.d
DROPIN_FILE="$DROPIN_DIR/20-history-write.conf"

mkdir -p "$DROPIN_DIR"

cat > "$DROPIN_FILE" <<'EOF'
[Service]
ExecStart=
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.dependency_monitor --history-db /opt/ai-defense-manager/data/ai-defense.db
ReadOnlyPaths=
ReadWritePaths=/opt/ai-defense-manager/data
EOF

systemctl daemon-reload

echo "===== EFFECTIVE MONITOR SERVICE ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart -p ReadWritePaths -p ReadOnlyPaths --no-pager

echo
echo "===== TIMER STATUS ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager

echo
echo "===== DROP-IN CONTENT ====="
cat "$DROPIN_FILE"
```

## 4.4 Checking the Results of the Scheduled Run

> **Run on: VM 230**

```bash
echo "===== DEPENDENCY MONITOR RECENT JOURNAL ====="
journalctl -u ai-defense-dependency-monitor.service \
  --no-pager -n 35 -o short-iso

echo
echo "===== EFFECTIVE SERVICE CONFIG ====="
systemctl show ai-defense-dependency-monitor.service \
  -p User -p Group -p ExecStart \
  -p ProtectSystem -p PrivateTmp \
  -p ReadWritePaths -p ReadOnlyPaths \
  -p Result -p ExecMainStatus --no-pager

echo
echo "===== PRODUCTION HISTORY COUNTS (READ ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    for table in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
    ):
        print(f"{table}:",
              conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0])

    print("LATEST_HISTORY:")
    for row in conn.execute("""
        SELECT checked_at, dependency, status, code
        FROM dependency_monitor_history
        ORDER BY id DESC LIMIT 6
    """):
        print(row)
PY
```

| Item checked | Result |
|---|---|
| systemd scheduled run | succeeded, exit code `0`, run as `ai-defense` |
| `--history-db` | specifies the production DB |
| History | 3 rows (latest 12:27:39 UTC on 2026-11-27) |
| DB, Ollama, Relay | `ready`, `reachable`, `reachable` |
| Audit log | still 4 entries (no state changes) |

# Closing Notes

In Part 87 we kept a history of the monitoring and made it possible to detect failures and recoveries.

| Item | Result |
|---|---|
| Module | `app/services/dependency_history.py` |
| Tables | `dependency_monitor_history` and `dependency_monitor_state` |
| Detection | `down` after two consecutive failures, `up` on recovery; audit log only on changes |
| CLI | keeps history only when `--history-db` is specified |
| Timer | a drop-in adds `--history-db` and records to the production DB |
| Tests | all 236 passed |

In the next part, Part 88, we build the foundation for notifying failures and recoveries (the notification Outbox).
