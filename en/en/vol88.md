---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 88: The Notification Outbox"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 88 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 87 it became possible to detect monitoring failures (`down`) and recoveries (`up`). Here we build the foundation for notifying them.

Notifications are not sent on the spot. They are first registered in the DB's "Outbox" (a place for notifications waiting to be sent), and a separate worker picks them up and sends them.

| Decision | Details |
|---|---|
| Notification events | `dependency_down` and `dependency_up`, only when the state changes |
| Registration | the state update, history and audit log, and registration in the Outbox, are done in the same transaction |
| Double registration | prevented by a unique event key |
| Sending | split off into a separate worker; on failure, retry at increasing intervals (exponential backoff), with an upper limit |
| Mutual exclusion when picking up | a lease (the right for a fixed time after picking up) and a lease token that changes each time it is picked up |

In this part the tests use only temporary DBs; the production DB, systemd and the API service are not changed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The Current Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== NOTIFICATION / ALERT IMPLEMENTATION SEARCH ====="
grep -RInE \
  'notification|notify|webhook|slack|alert|incident|email|smtp|telegram' \
  app tests \
  --include='*.py' \
  | head -100

echo
echo "===== EXISTING ROUTERS AND SERVICES ====="
find app -maxdepth 3 -type f \
  \( -path '*/api/*' -o -path '*/services/*' \) \
  -name '*.py' -printf '%p\n' | sort

echo
echo "===== SYSTEMD MONITOR UNITS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'dependency|timeout|fss|ai-defense'
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION GATEWAY: NOTIFY / EXECUTION ====="
grep -n -B 8 -A 18 -E \
  'def .*execute|def .*resolve|action_type|notify|succeeded|execution' \
  app/services/execution_gateway.py | head -180

echo
echo "===== APPROVAL SERVICE ====="
grep -n -B 6 -A 16 -E \
  'def |approve|reject|execution|audit|status' \
  app/services/action_approval.py | head -160

echo
echo "===== EXECUTION AND NOTIFY CALL SITES ====="
grep -RInE \
  'execute_approved|execute_action|notify|execution_gateway' \
  app --include='*.py' | head -120

echo
echo "===== NOTIFICATION CONFIGURATION KEYS ====="
grep -nEi \
  'slack|webhook|smtp|email|telegram|notification|notify' \
  app/core/config.py
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION GATEWAY: REMAINING IMPLEMENTATION ====="
sed -n '160,460p' app/services/execution_gateway.py

echo
echo "===== RECOVERY API ====="
sed -n '1,240p' app/api/recovery.py

echo
echo "===== EXECUTION GATEWAY TEST COVERAGE ====="
grep -n '^    def test_' tests/test_execution_gateway.py
```

There was no feature for actually sending notifications. `notify` in `execution_gateway.py` is only registered as a kind of action that can be approved; there is no sending processing, and no settings for notification destinations or webhooks.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY HISTORY SCHEMA ====="
grep -n -A 65 '^SCHEMA' app/services/dependency_history.py

echo
echo "===== INCIDENT TRANSITION RECORDING ====="
sed -n '90,190p' app/services/dependency_history.py

echo
echo "===== DEPENDENCY HISTORY TESTS ====="
grep -n '^    def test_' tests/test_dependency_history.py \
  tests/test_dependency_monitor_history_integration.py

echo
echo "===== PRODUCTION NOTIFICATION-RELATED TABLES ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT name, sql
        FROM sqlite_master
        WHERE type='table'
          AND (name LIKE '%dependency%'
               OR name LIKE '%notification%'
               OR name LIKE '%audit%')
        ORDER BY name
    """).fetchall()
    for name, sql in rows:
        print(f"\n--- {name} ---")
        print(sql)
PY
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY HISTORY: COMPLETE WRITE FUNCTION ====="
sed -n '57,190p' app/services/dependency_history.py

echo
echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,240p' app/cli/dependency_monitor.py

echo
echo "===== HISTORY INTEGRATION TEST FIXTURES ====="
sed -n '1,180p' tests/test_dependency_monitor_history_integration.py

echo
echo "===== PROJECT TEST CONFIGURATION ====="
find . -maxdepth 2 -type f \
  \( -name 'pyproject.toml' -o -name 'pytest.ini' -o -name 'setup.cfg' \) \
  -print
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== GIT WORKTREE STATUS ====="
git status --short 2>&1 | head -40

echo
echo "===== DEPENDENCY HISTORY MODULE HEADER ====="
sed -n '1,65p' app/services/dependency_history.py

echo
echo "===== DEPENDENCY HISTORY MODULE REMAINDER ====="
sed -n '150,320p' app/services/dependency_history.py

echo
echo "===== EXISTING OUTBOX / RETRY REFERENCES ====="
grep -R -n -E 'outbox|idempotency|next_attempt_at|retry_after|notification' \
  app tests --include='*.py' | head -80

echo
echo "===== PYTEST VERSION ====="
/opt/ai-defense-manager/venv/bin/python -m pytest --version
```

`record_dependency_check()` judges state changes, updates the state and records the audit log in the same transaction, and returns the change information. This is the starting point for creating notification events.

# Chapter 2: Building the Outbox

## 2.1 The Outbox Module

We create an independent module, `notification_outbox`, and its tests (this environment has no `pytest`, so we use `unittest`, as the existing tests do).

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

cat > app/services/notification_outbox.py <<'PY'
"""Transactional notification outbox primitives.

This module never sends notifications or opens the production database
implicitly. Callers explicitly supply a database path or connection.
"""

import json
import sqlite3
from datetime import datetime, timedelta, timezone
from pathlib import Path


SCHEMA = """
CREATE TABLE IF NOT EXISTS notification_outbox (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    event_key TEXT NOT NULL UNIQUE,
    event_type TEXT NOT NULL
        CHECK(event_type IN ('dependency_down', 'dependency_up')),
    dependency TEXT NOT NULL
        CHECK(dependency IN ('database', 'ollama', 'wazuh_relay')),
    previous_status TEXT NOT NULL
        CHECK(previous_status IN ('unknown', 'up', 'down')),
    current_status TEXT NOT NULL
        CHECK(current_status IN ('up', 'down')),
    occurred_at TEXT NOT NULL,
    payload TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK(status IN ('pending', 'sending', 'sent', 'dead_letter')),
    attempts INTEGER NOT NULL DEFAULT 0 CHECK(attempts >= 0),
    available_at TEXT NOT NULL,
    lease_until TEXT,
    sent_at TEXT,
    last_error TEXT
);

CREATE INDEX IF NOT EXISTS idx_notification_outbox_due
ON notification_outbox(status, available_at, id);
"""


def _connect(db_path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(str(db_path), timeout=5.0)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA busy_timeout = 5000")
    return conn


def initialize_notification_outbox(db_path: Path) -> None:
    """Initialize schema only at the explicitly supplied path."""
    with _connect(Path(db_path)) as conn:
        conn.executescript(SCHEMA)


def enqueue_dependency_transition(
    conn: sqlite3.Connection,
    transition: dict,
    occurred_at: str,
) -> bool:
    """Insert an event using the caller's transaction.

    Returns False for an already-enqueued event. Does not commit.
    """
    dependency = transition.get("dependency")
    previous = transition.get("from")
    current = transition.get("to")

    if dependency not in {"database", "ollama", "wazuh_relay"}:
        raise ValueError("Unknown dependency")
    if previous not in {"unknown", "up", "down"}:
        raise ValueError("Invalid previous status")
    if current not in {"up", "down"}:
        raise ValueError("Invalid current status")
    if not (
        (current == "down" and previous != "down")
        or (previous == "down" and current == "up")
    ):
        raise ValueError("Not an incident transition")
    if not isinstance(occurred_at, str) or not occurred_at:
        raise ValueError("Invalid event timestamp")

    event_type = "dependency_" + current
    event_key = (
        f"{dependency}:{previous}:{current}:{occurred_at}"
    )
    payload = json.dumps(
        {
            "dependency": dependency,
            "from": previous,
            "to": current,
            "occurred_at": occurred_at,
        },
        sort_keys=True,
        separators=(",", ":"),
    )

    cursor = conn.execute(
        """
        INSERT INTO notification_outbox
            (event_key, event_type, dependency, previous_status,
             current_status, occurred_at, payload, available_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(event_key) DO NOTHING
        """,
        (
            event_key, event_type, dependency, previous,
            current, occurred_at, payload, occurred_at,
        ),
    )
    return cursor.rowcount == 1


def claim_due_notifications(
    db_path: Path,
    now: str,
    limit: int = 10,
    lease_seconds: int = 60,
) -> list[dict]:
    """Claim due events; expired sending leases can be reclaimed."""
    if not 1 <= limit <= 100:
        raise ValueError("limit must be between 1 and 100")
    if lease_seconds < 1:
        raise ValueError("lease_seconds must be positive")

    now_dt = datetime.fromisoformat(now)
    lease_until = (
        now_dt + timedelta(seconds=lease_seconds)
    ).isoformat()

    with _connect(Path(db_path)) as conn:
        conn.execute("BEGIN IMMEDIATE")
        rows = conn.execute(
            """
            SELECT id
            FROM notification_outbox
            WHERE
                (status = 'pending' AND available_at <= ?)
                OR
                (status = 'sending' AND lease_until <= ?)
            ORDER BY id
            LIMIT ?
            """,
            (now, now, limit),
        ).fetchall()

        ids = [row["id"] for row in rows]
        for event_id in ids:
            conn.execute(
                """
                UPDATE notification_outbox
                SET status = 'sending',
                    attempts = attempts + 1,
                    lease_until = ?
                WHERE id = ?
                """,
                (lease_until, event_id),
            )

        if not ids:
            return []

        placeholders = ",".join("?" for _ in ids)
        claimed = conn.execute(
            f"""
            SELECT *
            FROM notification_outbox
            WHERE id IN ({placeholders})
            ORDER BY id
            """,
            ids,
        ).fetchall()
        return [dict(row) for row in claimed]


def mark_notification_sent(
    db_path: Path,
    event_id: int,
    sent_at: str,
) -> bool:
    with _connect(Path(db_path)) as conn:
        cursor = conn.execute(
            """
            UPDATE notification_outbox
            SET status = 'sent', sent_at = ?, lease_until = NULL,
                last_error = NULL
            WHERE id = ? AND status = 'sending'
            """,
            (sent_at, event_id),
        )
        return cursor.rowcount == 1


def mark_notification_failed(
    db_path: Path,
    event_id: int,
    error_code: str,
    now: str,
    max_attempts: int = 5,
    base_delay_seconds: int = 30,
) -> str:
    """Schedule bounded exponential retry or move to dead_letter."""
    if max_attempts < 1 or base_delay_seconds < 1:
        raise ValueError("Retry limits must be positive")
    if not isinstance(error_code, str) or not error_code:
        raise ValueError("An error code is required")

    with _connect(Path(db_path)) as conn:
        row = conn.execute(
            """
            SELECT attempts FROM notification_outbox
            WHERE id = ? AND status = 'sending'
            """,
            (event_id,),
        ).fetchone()
        if row is None:
            raise ValueError("Notification is not currently claimed")

        if row["attempts"] >= max_attempts:
            status = "dead_letter"
            available_at = now
        else:
            status = "pending"
            delay = base_delay_seconds * (2 ** (row["attempts"] - 1))
            available_at = (
                datetime.fromisoformat(now)
                + timedelta(seconds=delay)
            ).isoformat()

        conn.execute(
            """
            UPDATE notification_outbox
            SET status = ?, available_at = ?, lease_until = NULL,
                last_error = ?
            WHERE id = ?
            """,
            (status, available_at, error_code[:128], event_id),
        )
        return status
PY

cat > tests/test_notification_outbox.py <<'PY'
import sqlite3
import tempfile
import unittest
from datetime import datetime, timezone
from pathlib import Path

from app.services.notification_outbox import (
    claim_due_notifications,
    enqueue_dependency_transition,
    initialize_notification_outbox,
    mark_notification_failed,
    mark_notification_sent,
)


class TestNotificationOutbox(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-notification-outbox-"
        )
        self.db_path = Path(self.temp_dir.name) / "outbox.db"
        initialize_notification_outbox(self.db_path)
        self.now = "2026-11-27T12:00:00+00:00"

    def tearDown(self):
        self.temp_dir.cleanup()

    def enqueue(self):
        with sqlite3.connect(self.db_path) as conn:
            return enqueue_dependency_transition(
                conn,
                {"dependency": "ollama", "from": "up", "to": "down"},
                self.now,
            )

    def test_enqueue_is_idempotent(self):
        self.assertTrue(self.enqueue())
        self.assertFalse(self.enqueue())
        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM notification_outbox"
            ).fetchone()[0]
        self.assertEqual(count, 1)

    def test_non_transition_is_rejected(self):
        with sqlite3.connect(self.db_path) as conn:
            with self.assertRaises(ValueError):
                enqueue_dependency_transition(
                    conn,
                    {"dependency": "ollama", "from": "up", "to": "up"},
                    self.now,
                )

    def test_claim_and_mark_sent(self):
        self.enqueue()
        claimed = claim_due_notifications(self.db_path, self.now)
        self.assertEqual(len(claimed), 1)
        self.assertEqual(claimed[0]["status"], "sending")
        self.assertEqual(claimed[0]["attempts"], 1)

        self.assertTrue(
            mark_notification_sent(
                self.db_path, claimed[0]["id"], self.now
            )
        )
        self.assertEqual(
            claim_due_notifications(self.db_path, self.now), []
        )

    def test_failure_retries_then_dead_letters(self):
        self.enqueue()
        first = claim_due_notifications(self.db_path, self.now)[0]
        status = mark_notification_failed(
            self.db_path, first["id"], "network_error",
            self.now, max_attempts=2, base_delay_seconds=30,
        )
        self.assertEqual(status, "pending")

        later = "2026-11-27T12:00:31+00:00"
        second = claim_due_notifications(self.db_path, later)[0]
        self.assertEqual(second["attempts"], 2)

        status = mark_notification_failed(
            self.db_path, second["id"], "network_error",
            later, max_attempts=2, base_delay_seconds=30,
        )
        self.assertEqual(status, "dead_letter")

    def test_expired_lease_can_be_reclaimed(self):
        self.enqueue()
        first = claim_due_notifications(
            self.db_path, self.now, lease_seconds=10
        )[0]
        later = "2026-11-27T12:00:11+00:00"
        second = claim_due_notifications(self.db_path, later)[0]
        self.assertEqual(first["id"], second["id"])
        self.assertEqual(second["attempts"], 2)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== OUTBOX UNIT TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox -v
```

The 5 basic Outbox tests passed (preventing double registration, picking up what to send, marking as sent, exponential backoff, the retry limit, and re-claiming an expired lease).

## 2.2 Making the State Change and Outbox Registration One

By default, notifications are not registered, so the behavior of the running production timer does not change. Only when notification registration is enabled is the write to the Outbox included in the same transaction.

> **Run on: VM 230**

```bash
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
```

The rollback test failed. Failure detection is "two consecutive" by default, so a single failure after a success, as in the test, does not change `up → down`, and no INSERT into the Outbox happened. We fix the test to "first failure → the change happens on the second failure".

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox_integration.py")
source = path.read_text()

old = '''        record_dependency_check(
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
'''
new = '''        record_dependency_check(
            db, self.healthy,
            checked_at="2026-11-27T12:00:00+00:00",
        )
        record_dependency_check(
            db, self.failed,
            checked_at="2026-11-27T12:05:00+00:00",
        )

        with self.assertRaises(sqlite3.OperationalError):
            record_dependency_check(
                db, self.failed,
                checked_at="2026-11-27T12:10:00+00:00",
                enqueue_notifications=True,
            )
            # The second failure triggers up -> down.
            # The outbox table is intentionally absent.
'''
if old not in source:
    raise SystemExit("Expected test block not found")

path.write_text(source.replace(old, new, 1))
PY

echo "===== OUTBOX AND INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_notification_outbox_integration.py")
source = path.read_text()

old = '''        self.assertEqual(state, ("up", 0))
        self.assertEqual(history_count, 3)
'''
new = '''        # The first failure committed; only the second transaction rolled back.
        self.assertEqual(state, ("up", 1))
        self.assertEqual(history_count, 6)
'''
if old not in source:
    raise SystemExit("Expected assertions not found")

path.write_text(source.replace(old, new, 1))
PY

echo "===== OUTBOX AND INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
```

All 8 passed.

1. Register notification events only on failure and recovery
2. Do the monitoring history, state, audit log and Outbox registration in the same transaction
3. When Outbox registration fails, roll back the state change too

## 2.3 The Full Test Suite

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY / OUTBOX REGRESSION ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_history \
  tests.test_dependency_monitor_history_integration \
  tests.test_dependency_monitor \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_monitor_api \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v

echo
echo "===== FULL UNIT TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1 \
  | tail -60
```

All 244 passed.

# Chapter 3: Rejecting Updates from Old Workers

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DEPENDENCY-RELATED TEST FILES ====="
find tests -maxdepth 1 -type f -name '*dependenc*' -printf '%f\n' | sort

echo
echo "===== OUTBOX IMPLEMENTATION ====="
sed -n '1,280p' app/services/notification_outbox.py

echo
echo "===== OUTBOX TESTS ====="
sed -n '1,260p' tests/test_notification_outbox.py

echo
echo "===== OUTBOX INTEGRATION TESTS ====="
sed -n '1,240p' tests/test_notification_outbox_integration.py

echo
echo "===== CURRENT WORKTREE ====="
git status --short 2>&1 | head -60
```

With the current lease method, even if another worker re-claims an event after the lease expires, the old worker can still later update it to `sent` or `failed`. We issue a different lease token each time an event is picked up, and check that token when updating the result.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/notification_outbox.py")
s = p.read_text()

s = s.replace(
    "import sqlite3\n",
    "import sqlite3\nimport uuid\n",
    1,
)
s = s.replace(
    "    lease_until TEXT,\n",
    "    lease_until TEXT,\n    lease_token TEXT,\n",
    1,
)

s = s.replace(
    """        for event_id in ids:
            conn.execute(
                \"\"\"
                UPDATE notification_outbox
                SET status = 'sending',
                    attempts = attempts + 1,
                    lease_until = ?
                WHERE id = ?
                \"\"\",
                (lease_until, event_id),
            )
""",
    """        for event_id in ids:
            token = uuid.uuid4().hex
            conn.execute(
                \"\"\"
                UPDATE notification_outbox
                SET status = 'sending',
                    attempts = attempts + 1,
                    lease_until = ?,
                    lease_token = ?
                WHERE id = ?
                \"\"\",
                (lease_until, token, event_id),
            )
""",
    1,
)

s = s.replace(
    """def mark_notification_sent(
    db_path: Path,
    event_id: int,
    sent_at: str,
) -> bool:""",
    """def mark_notification_sent(
    db_path: Path,
    event_id: int,
    lease_token: str,
    sent_at: str,
) -> bool:""",
    1,
)
s = s.replace(
    """            SET status = 'sent', sent_at = ?, lease_until = NULL,
                last_error = NULL
            WHERE id = ? AND status = 'sending'
            \"\"\",
            (sent_at, event_id),""",
    """            SET status = 'sent', sent_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = NULL
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            \"\"\",
            (sent_at, event_id, lease_token),""",
    1,
)

s = s.replace(
    """    event_id: int,
    error_code: str,
    now: str,""",
    """    event_id: int,
    lease_token: str,
    error_code: str,
    now: str,""",
    1,
)
s = s.replace(
    """            SELECT attempts FROM notification_outbox
            WHERE id = ? AND status = 'sending'
            \"\"\",
            (event_id,),""",
    """            SELECT attempts FROM notification_outbox
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            \"\"\",
            (event_id, lease_token),""",
    1,
)
s = s.replace(
    """            SET status = ?, available_at = ?, lease_until = NULL,
                last_error = ?
            WHERE id = ?
            \"\"\",
            (status, available_at, error_code[:128], event_id),""",
    """            SET status = ?, available_at = ?, lease_until = NULL,
                lease_token = NULL, last_error = ?
            WHERE id = ? AND status = 'sending' AND lease_token = ?
            \"\"\",
            (status, available_at, error_code[:128], event_id, lease_token),""",
    1,
)

p.write_text(s)

p = Path("tests/test_notification_outbox.py")
s = p.read_text()
s = s.replace(
    """self.db_path, claimed[0]["id"], self.now
""",
    """self.db_path, claimed[0]["id"],
                claimed[0]["lease_token"], self.now
""",
    1,
)
s = s.replace(
    """self.db_path, first["id"], "network_error",
""",
    """self.db_path, first["id"], first["lease_token"], "network_error",
""",
    1,
)
s = s.replace(
    """self.db_path, second["id"], "network_error",
""",
    """self.db_path, second["id"], second["lease_token"], "network_error",
""",
    1,
)

insert = '''
    def test_stale_lease_owner_cannot_update_reclaimed_event(self):
        self.enqueue()
        first = claim_due_notifications(
            self.db_path, self.now, lease_seconds=10
        )[0]
        later = "2026-11-27T12:00:11+00:00"
        second = claim_due_notifications(self.db_path, later)[0]

        self.assertNotEqual(
            first["lease_token"], second["lease_token"]
        )
        self.assertFalse(
            mark_notification_sent(
                self.db_path, first["id"],
                first["lease_token"], later
            )
        )
        with self.assertRaises(ValueError):
            mark_notification_failed(
                self.db_path, first["id"], first["lease_token"],
                "stale_worker", later
            )
        self.assertTrue(
            mark_notification_sent(
                self.db_path, second["id"],
                second["lease_token"], later
            )
        )

'''
anchor = '    def test_expired_lease_can_be_reclaimed(self):\n'
if anchor not in s:
    raise SystemExit("Test insertion anchor not found")
s = s.replace(anchor, insert + anchor, 1)
p.write_text(s)
PY

echo "===== OUTBOX FENCING TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration -v
```

All 9 passed. We confirmed that for an event re-claimed after expiry, both `sent` and `failed` updates from the old worker are rejected, and only the new worker can finalize it.

# Closing Notes

In Part 88 we built the notification Outbox.

| Item | Result |
|---|---|
| Outbox | `notification_outbox`: prevents double registration, exponential backoff, retry limit, leases |
| Registration | only on failure and recovery, in the same transaction as the state change (disabled by default) |
| Mutual exclusion | a lease token that changes each time it is picked up rejects updates from old workers |
| Tests | all 244 passed |
| Production | not deployed yet |

In the next part, Part 89, as preparation for sending notifications by email (SMTP), we set up the mail relay server.
