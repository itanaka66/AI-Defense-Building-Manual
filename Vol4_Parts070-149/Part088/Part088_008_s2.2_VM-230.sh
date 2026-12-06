cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/dependency_history.py")
source = path.read_text()

if "from app.services.notification_outbox import enqueue_dependency_transition" not in source:
    source = source.replace(
        "from typing import Mapping\n",
        "from typing import Mapping\n\n"
        "from app.services.notification_outbox import "
        "enqueue_dependency_transition\n",
        1,
    )

old_sig = """    checked_at: str | None = None,
) -> dict:
    \"\"\"Persist one monitoring pass and update state atomically.\"\"\""""
new_sig = """    checked_at: str | None = None,
    enqueue_notifications: bool = False,
) -> dict:
    \"\"\"Persist monitoring state and optionally enqueue transitions atomically.\"\"\""""
if old_sig not in source:
    raise SystemExit("Function signature anchor not found")
source = source.replace(old_sig, new_sig, 1)

old_transition = """                conn.execute(
                    \"\"\"
                    INSERT INTO audit_logs
                        (occurred_at, actor, action, target_type, target_id)
                    VALUES (?, 'dependency-monitor', ?, 'dependency', ?)
                    \"\"\",
                    (
                        timestamp,
                        \"dependency_\" + new_status,
                        name,
                    ),
                )
"""
new_transition = old_transition + """
                if enqueue_notifications:
                    enqueue_dependency_transition(
                        conn, transition, timestamp
                    )
"""
if old_transition not in source:
    raise SystemExit("Transition anchor not found")
source = source.replace(old_transition, new_transition, 1)

path.write_text(source)
PY

cat > tests/test_notification_outbox_integration.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path

from app.services.dependency_history import (
    initialize_dependency_history,
    record_dependency_check,
)
from app.services.notification_outbox import (
    initialize_notification_outbox,
)


class TestNotificationOutboxIntegration(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-outbox-integration-"
        )
        self.db_path = Path(self.temp_dir.name) / "integration.db"
        initialize_dependency_history(self.db_path)
        initialize_notification_outbox(self.db_path)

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
                "status": "ok", "code": "ready", "latency_ms": 1
            },
            "ollama": {
                "status": "ok", "code": "reachable", "latency_ms": 2
            },
            "wazuh_relay": {
                "status": "ok", "code": "reachable", "latency_ms": 3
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

    def record(self, dependencies, timestamp):
        return record_dependency_check(
            self.db_path,
            dependencies,
            checked_at=timestamp,
            enqueue_notifications=True,
        )

    def test_only_incident_transitions_create_outbox_events(self):
        self.record(self.healthy, "2026-11-27T12:00:00+00:00")
        self.record(self.failed, "2026-11-27T12:05:00+00:00")
        down = self.record(
            self.failed, "2026-11-27T12:10:00+00:00"
        )
        self.assertEqual(
            down["transitions"],
            [{"dependency": "ollama", "from": "up", "to": "down"}],
        )

        recovered = self.record(
            self.healthy, "2026-11-27T12:15:00+00:00"
        )
        self.assertEqual(
            recovered["transitions"],
            [{"dependency": "ollama", "from": "down", "to": "up"}],
        )

        with sqlite3.connect(self.db_path) as conn:
            events = conn.execute("""
                SELECT event_type, dependency, previous_status,
                       current_status, status
                FROM notification_outbox
                ORDER BY id
            """).fetchall()
            history_count = conn.execute(
                "SELECT COUNT(*) FROM dependency_monitor_history"
            ).fetchone()[0]
            audit_count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]

        self.assertEqual(
            events,
            [
                ("dependency_down", "ollama", "up", "down", "pending"),
                ("dependency_up", "ollama", "down", "up", "pending"),
            ],
        )
        self.assertEqual(history_count, 12)
        self.assertEqual(audit_count, 2)

    def test_default_mode_does_not_require_outbox_table(self):
        db = Path(self.temp_dir.name) / "legacy.db"
        initialize_dependency_history(db)
        with sqlite3.connect(db) as conn:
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

        result = record_dependency_check(
            db, self.healthy,
            checked_at="2026-11-27T12:00:00+00:00",
        )
        self.assertEqual(result["transitions"], [])

    def test_outbox_failure_rolls_back_transition_transaction(self):
        db = Path(self.temp_dir.name) / "rollback.db"
        initialize_dependency_history(db)
        with sqlite3.connect(db) as conn:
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

        record_dependency_check(
            db, self.healthy,
            checked_at="2026-11-27T12:00:00+00:00",
        )

        with self.assertRaises(sqlite3.OperationalError):
            record_dependency_check(
                db, self.failed,
                checked_at="2026-11-27T12:05:00+00:00",
                enqueue_notifications=True,
            )
            # The outbox table is intentionally absent.

        with sqlite3.connect(db) as conn:
            state = conn.execute("""
                SELECT health_status, consecutive_failures
                FROM dependency_monitor_state
                WHERE dependency = 'ollama'
            """).fetchone()
            history_count = conn.execute(
                "SELECT COUNT(*) FROM dependency_monitor_history"
            ).fetchone()[0]

        self.assertEqual(state, ("up", 0))
        self.assertEqual(history_count, 3)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== OUTBOX INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
