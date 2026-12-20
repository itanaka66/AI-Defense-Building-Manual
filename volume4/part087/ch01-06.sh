# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 1: The History and Detection Module
# Section: 1.2 Building and Testing It
# Run on: VM 230
# Script 6 of chapter 1 in this part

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
