# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 2: Checking on a Temporary DB
# Section: 2.3 Lease Expiry
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
    claim_due_notifications,
    mark_notification_sent,
)

def ts(delta=0):
    return (
        datetime.now(timezone.utc) + timedelta(seconds=delta)
    ).isoformat()

with tempfile.TemporaryDirectory(prefix="aidm-lease-e2e-") as tmp:
    db = Path(tmp) / "lease.db"
    initialize_notification_outbox(db)

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            ts(-120),
        )

    # Worker A claims the event
    first = claim_due_notifications(
        db, ts(), limit=1, lease_seconds=2
    )
    assert len(first) == 1
    token_a = first[0]["lease_token"]
    print("WORKER_A_CLAIMED:", first[0]["id"])
    print("WORKER_A_TOKEN_PRESENT:", bool(token_a))

    # Worker B cannot claim it before the lease expires
    before_expiry = claim_due_notifications(
        db, ts(1), limit=1, lease_seconds=2
    )
    print("BEFORE_EXPIRY_RECLAIM:", len(before_expiry))
    assert before_expiry == []

    # Advance the time to reproduce lease expiry
    reclaimed = claim_due_notifications(
        db, ts(3), limit=1, lease_seconds=120
    )
    assert len(reclaimed) == 1
    token_b = reclaimed[0]["lease_token"]
    print("WORKER_B_RECLAIMED:", reclaimed[0]["id"])
    print("TOKEN_CHANGED:", token_a != token_b)
    assert token_a != token_b

    # The old Worker A cannot update it
    stale_update = mark_notification_sent(
        db, reclaimed[0]["id"], token_a, ts()
    )
    print("STALE_WORKER_UPDATE:", stale_update)
    assert stale_update is False

    # The new Worker B can finalize it normally
    valid_update = mark_notification_sent(
        db, reclaimed[0]["id"], token_b, ts()
    )
    print("CURRENT_WORKER_UPDATE:", valid_update)
    assert valid_update is True

    with sqlite3.connect(db) as conn:
        row = conn.execute("""
            SELECT status, attempts, lease_token, sent_at
            FROM notification_outbox
        """).fetchone()
        print("FINAL_ROW:", row)
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

    assert row[0] == "sent"
    assert row[1] == 2
    assert row[2] is None
    assert row[3] is not None

print("LEASE_E2E_RESULT: PASS")
PY
