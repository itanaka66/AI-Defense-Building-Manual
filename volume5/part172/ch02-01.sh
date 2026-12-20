# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 2: Reconciliation on VM 230
# Section: 2.1 Running Two Reconciliations at Once
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
import json
import sqlite3
import tempfile
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from app.services.firewall_authorization_outbox import (
    enqueue_authorization,
    initialize_schema,
    mark_authorization_registered,
)

operation_id = "11111111-1111-4111-8111-111111111111"
execution_id = "22222222-2222-4222-8222-222222222222"
digest = "b" * 64
response = json.dumps({
    "ok": True,
    "action": "lookup",
    "operation_id": operation_id,
    "status": "authorized",
    "expires_at": 1797033900,
    "request_digest": digest,
    "mutated": False,
}, sort_keys=True, separators=(",", ":"))

with tempfile.TemporaryDirectory(prefix="outbox-race-") as tmp:
    db = str(Path(tmp) / "race.db")
    conn = sqlite3.connect(db, timeout=10)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys=ON")
    conn.execute("CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)")
    conn.execute("INSERT INTO execution_records VALUES (?)", (execution_id,))
    conn.commit()
    conn.execute("BEGIN IMMEDIATE")
    initialize_schema(conn)
    enqueue_authorization(
        conn,
        operation_id=operation_id,
        execution_id=execution_id,
        jti="a" * 64,
        token="isolated-test-token",
        request_digest=digest,
        created_at="2026-12-12T00:00:00Z",
    )
    conn.commit()
    conn.execute("BEGIN IMMEDIATE")
    conn.execute(
        "UPDATE firewall_authorization_outbox SET status=? WHERE operation_id=?",
        ("unknown", operation_id),
    )
    conn.commit()
    conn.close()

    barrier = threading.Barrier(2)

    def worker(number):
        c = sqlite3.connect(db, timeout=10)
        c.row_factory = sqlite3.Row
        c.execute("PRAGMA foreign_keys=ON")
        try:
            barrier.wait(timeout=5)
            c.execute("BEGIN IMMEDIATE")
            result = mark_authorization_registered(
                c,
                operation_id=operation_id,
                request_digest=digest,
                response_json=response,
                registered_at=f"2026-12-13T00:00:0{number}Z",
            )
            c.commit()
            return ("SUCCESS", result)
        except Exception as exc:
            if c.in_transaction:
                c.rollback()
            return ("ERROR", type(exc).__name__, str(exc))
        finally:
            c.close()

    with ThreadPoolExecutor(max_workers=2) as pool:
        results = list(pool.map(worker, (1, 2)))

    check = sqlite3.connect(db)
    row = check.execute(
        "SELECT status, COUNT(*) OVER() FROM firewall_authorization_outbox"
    ).fetchone()
    print("WORKER_RESULTS", results)
    print("FINAL_STATUS", row[0])
    print("ROW_COUNT", row[1])
    check.close()
'
