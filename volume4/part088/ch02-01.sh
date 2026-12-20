# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 88 — Chapter 2: Building the Outbox
# Section: 2.1 The Outbox Module
# Run on: VM 230
# Script 1 of chapter 2 in this part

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
