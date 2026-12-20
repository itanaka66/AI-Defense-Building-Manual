# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 3: Checking on a Temporary DB
# Section: 3.2 Retries and the Dead Letter
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager
set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path

from app.services.notification_outbox import (
    initialize_notification_outbox,
    enqueue_dependency_transition,
    claim_due_notifications,
    mark_notification_failed,
)

with tempfile.TemporaryDirectory(prefix="aidm-retry-dlq-") as tmp:
    db = Path(tmp) / "retry.db"
    initialize_notification_outbox(db)

    transition = {
        "dependency": "ollama",
        "from": "up",
        "to": "down",
    }

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn, transition, "2026-11-27T12:00:00+00:00"
        )

    attempts = [
        ("2026-11-27T12:00:00+00:00", "2026-11-27T12:00:30+00:00"),
        ("2026-11-27T12:00:30+00:00", "2026-11-27T12:01:30+00:00"),
        ("2026-11-27T12:01:30+00:00", None),
    ]

    for number, (now, next_due) in enumerate(attempts, start=1):
        claimed = claim_due_notifications(db, now, limit=1)
        assert len(claimed) == 1, f"Attempt {number}: claim failed"

        event = claimed[0]
        status = mark_notification_failed(
            db,
            event["id"],
            event["lease_token"],
            "smtp_runtimeerror",
            now,
            max_attempts=3,
            base_delay_seconds=30,
        )

        with sqlite3.connect(db) as conn:
            row = conn.execute("""
                SELECT status, attempts, available_at,
                       lease_until, lease_token, last_error
                FROM notification_outbox WHERE id = ?
            """, (event["id"],)).fetchone()

        print(f"ATTEMPT_{number}: status={status}, row={row}")

        assert row[1] == number
        assert row[3] is None and row[4] is None
        assert row[5] == "smtp_runtimeerror"

        if next_due is not None:
            assert status == "pending"
            assert row[2] == next_due
        else:
            assert status == "dead_letter"

    assert claim_due_notifications(
        db, "2026-11-27T12:10:00+00:00"
    ) == []

    print("RETRY_BACKOFF=PASS")
    print("LEASE_RELEASE=PASS")
    print("DEAD_LETTER=PASS")
PY
