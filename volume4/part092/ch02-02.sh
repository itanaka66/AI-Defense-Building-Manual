# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 92 — Chapter 2: Checking on a Temporary DB
# Section: 2.1 The Normal Flow
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import json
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

with tempfile.TemporaryDirectory(prefix="aidm-worker-e2e-") as tmp:
    db = Path(tmp) / "e2e.db"
    initialize_notification_outbox(db)

    event_time = (
        datetime.now(timezone.utc) - timedelta(minutes=1)
    ).isoformat()

    with sqlite3.connect(db) as conn:
        inserted = enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            event_time,
        )
        print("EVENT_INSERTED:", inserted)
        print("EVENT_TIME_UTC:", event_time)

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
            "app.services.notification_worker.send_notification"
        ) as mock_send:
            result = run_notification_worker(db, limit=1)
            print("WORKER_RESULT:", json.dumps(result, ensure_ascii=False))
            print("MOCK_SEND_CALLS:", mock_send.call_count)

    with sqlite3.connect(db) as conn:
        row = conn.execute("""
            SELECT status, attempts, lease_token, last_error
            FROM notification_outbox
        """).fetchone()
        print("OUTBOX_ROW:", row)
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

    assert inserted is True
    assert result == {
        "status": "ok",
        "claimed": 1,
        "sent": 1,
        "failed": 0,
        "unconfirmed": 0,
    }
    assert mock_send.call_count == 1
    assert row == ("sent", 1, None, None)

print("E2E_RESULT: PASS")
PY
