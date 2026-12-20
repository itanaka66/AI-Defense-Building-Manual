# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 3: Checking on a Temporary DB
# Section: 3.1 From Registration to Marking as Sent
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager
set -e

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.core import config
from app.services.dependency_history import (
    initialize_dependency_history,
    record_dependency_check,
)
from app.services.notification_outbox import initialize_notification_outbox
from app.services.notification_worker import run_notification_worker

healthy = {
    "database": {"status": "ok", "code": "ready", "latency_ms": 1},
    "ollama": {"status": "ok", "code": "reachable", "latency_ms": 2},
    "wazuh_relay": {"status": "ok", "code": "reachable", "latency_ms": 3},
}
failed = {
    **healthy,
    "ollama": {
        "status": "unavailable",
        "code": "timeout",
        "latency_ms": 3000,
    },
}

with tempfile.TemporaryDirectory(prefix="aidm-worker-e2e-") as tmp:
    db = Path(tmp) / "worker-e2e.db"
    initialize_dependency_history(db)
    initialize_notification_outbox(db)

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
        db, healthy, checked_at="2026-11-27T11:50:00+00:00",
        enqueue_notifications=True,
    )
    record_dependency_check(
        db, failed, checked_at="2026-11-27T11:55:00+00:00",
        enqueue_notifications=True,
    )
    transition = record_dependency_check(
        db, failed, checked_at="2026-11-27T12:00:00+00:00",
        enqueue_notifications=True,
    )

    print("TRANSITIONS=", transition["transitions"])

    with patch.multiple(
        config.settings,
        smtp_enabled=True,
        smtp_host="192.168.0.155",
        smtp_port=587,
        smtp_username="test-user",
        smtp_password="test-password",
        smtp_from="noreply@easywrider.com",
        smtp_to="test@example.invalid",
        smtp_timeout_seconds=15,
        smtp_tls_server_name="smtp-relay.easywrider.com",
    ):
        with patch(
            "app.services.notification_worker.send_notification"
        ) as send:
            result = run_notification_worker(db, limit=10)
            print("WORKER_RESULT=", result)
            print("MOCK_SEND_CALL_COUNT=", send.call_count)
            if send.call_count:
                print(
                    "TLS_SERVER_NAME=",
                    send.call_args.kwargs.get("tls_server_name"),
                )
                print(
                    "EVENT_DEPENDENCY=",
                    send.call_args.args[0]["dependency"],
                )

    with sqlite3.connect(db) as conn:
        rows = conn.execute("""
            SELECT event_type, dependency, status, attempts,
                   lease_token, sent_at
            FROM notification_outbox
            ORDER BY id
        """).fetchall()

    print("FINAL_OUTBOX_ROWS=", rows)

    assert transition["transitions"] == [
        {"dependency": "ollama", "from": "up", "to": "down"}
    ]
    assert result == {
        "status": "ok",
        "claimed": 1,
        "sent": 1,
        "failed": 0,
        "unconfirmed": 0,
    }
    assert send.call_count == 1
    assert rows[0][0:4] == ("dependency_down", "ollama", "sent", 1)
    assert rows[0][4] is None and rows[0][5] is not None

    print("INTEGRATION_TEST=PASS")
PY
