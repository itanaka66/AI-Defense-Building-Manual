# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 2: Checking on a Temporary DB
# Section: 2.2 Send Failures and the Dead Letter
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
)
from app.services.notification_worker import run_notification_worker

def now():
    return datetime.now(timezone.utc).isoformat()

with tempfile.TemporaryDirectory(prefix="aidm-worker-failure-") as tmp:
    db = Path(tmp) / "failure.db"
    initialize_notification_outbox(db)

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            (datetime.now(timezone.utc) - timedelta(minutes=2)).isoformat(),
        )

    with patch("app.services.notification_worker.settings") as cfg:
        cfg.smtp_enabled = True
        cfg.smtp_host = "mock.invalid"
        cfg.smtp_port = 587
        cfg.smtp_from = "test@example.invalid"
        cfg.smtp_to = "test@example.invalid"
        cfg.smtp_username = None
        cfg.smtp_password = None
        cfg.smtp_timeout_seconds = 1
        cfg.smtp_tls_server_name = None

        with patch(
            "app.services.notification_worker.send_notification",
            side_effect=RuntimeError("sensitive SMTP response"),
        ) as mock_send:
            for attempt in range(1, 6):
                result = run_notification_worker(db, limit=1)

                with sqlite3.connect(db) as conn:
                    row = conn.execute("""
                        SELECT status, attempts, lease_token, last_error
                        FROM notification_outbox
                    """).fetchone()

                print(
                    f"ATTEMPT_{attempt}:",
                    result,
                    "ROW=", row,
                )

                assert result["failed"] == 1
                assert row[1] == attempt
                assert row[2] is None
                assert row[3] == "smtp_runtimeerror"
                assert "sensitive" not in row[3]

                if attempt < 5:
                    assert row[0] == "pending"
                    # Advance the time only in the temporary DB so the next retry is possible
                    with sqlite3.connect(db) as conn:
                        conn.execute("""
                            UPDATE notification_outbox
                            SET available_at = ?
                        """, (
                            (datetime.now(timezone.utc)
                             - timedelta(seconds=1)).isoformat(),
                        ))
                else:
                    assert row[0] == "dead_letter"

            print("MOCK_SEND_CALLS:", mock_send.call_count)
            assert mock_send.call_count == 5

    with sqlite3.connect(db) as conn:
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

print("FAILURE_E2E_RESULT: PASS")
PY
