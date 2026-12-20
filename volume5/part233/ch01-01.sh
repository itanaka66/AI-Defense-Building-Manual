# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 233 — Chapter 1: The Notification Service
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && cat > app/services/firewall_claim_notification.py <<'PY'
"""Transactional notification outbox for firewall Claim lifecycle events.

This module never sends notifications or opens a production database
implicitly. Callers explicitly supply a database path or connection.
"""

import json
import sqlite3
from pathlib import Path


SCHEMA = """
CREATE TABLE IF NOT EXISTS firewall_claim_notification_outbox (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    event_key TEXT NOT NULL UNIQUE,
    claim_id TEXT NOT NULL,
    operation_id TEXT NOT NULL,
    event_type TEXT NOT NULL CHECK(event_type IN (
        'claim_unknown', 'claim_recovery_required',
        'claim_recovered_after_unknown'
    )),
    occurred_at TEXT NOT NULL,
    payload TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN (
        'pending', 'sending', 'sent', 'dead_letter'
    )),
    attempts INTEGER NOT NULL DEFAULT 0 CHECK(attempts >= 0),
    available_at TEXT NOT NULL,
    lease_until TEXT,
    lease_token TEXT,
    sent_at TEXT,
    last_error TEXT
);

CREATE INDEX IF NOT EXISTS idx_firewall_claim_notification_due
ON firewall_claim_notification_outbox(status, available_at, id);
"""


def _connect(db_path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(str(db_path), timeout=5.0)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA busy_timeout = 5000")
    return conn


def initialize_firewall_claim_notification_outbox(
    db_path: Path,
) -> None:
    """Initialize the dedicated schema at an explicitly supplied path."""
    with _connect(Path(db_path)) as conn:
        conn.executescript(SCHEMA)


def enqueue_claim_notification(
    conn: sqlite3.Connection,
    *,
    claim_id: str,
    operation_id: str,
    event_type: str,
    occurred_at: str,
    payload: dict,
) -> bool:
    """Insert a Claim lifecycle event using the caller's transaction.

    Returns False for an already-enqueued event. Does not commit.
    """
    if not isinstance(claim_id, str) or not claim_id:
        raise ValueError("Invalid claim_id")
    if not isinstance(operation_id, str) or not operation_id:
        raise ValueError("Invalid operation_id")
    if event_type not in {
        "claim_unknown",
        "claim_recovery_required",
        "claim_recovered_after_unknown",
    }:
        raise ValueError("Invalid Claim notification event_type")
    if not isinstance(occurred_at, str) or not occurred_at:
        raise ValueError("Invalid event timestamp")
    if not isinstance(payload, dict):
        raise ValueError("Notification payload must be an object")

    event_key = f"{claim_id}:{event_type}"
    notification_payload = json.dumps(
        {
            "claim_id": claim_id,
            "operation_id": operation_id,
            "event_type": event_type,
            "occurred_at": occurred_at,
            "details": payload,
        },
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=True,
        allow_nan=False,
    )

    cursor = conn.execute(
        """
        INSERT INTO firewall_claim_notification_outbox
            (event_key, claim_id, operation_id, event_type,
             occurred_at, payload, available_at)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(event_key) DO NOTHING
        """,
        (
            event_key,
            claim_id,
            operation_id,
            event_type,
            occurred_at,
            notification_payload,
            occurred_at,
        ),
    )
    return cursor.rowcount == 1
PY
