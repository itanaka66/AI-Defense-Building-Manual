# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 3: When Sending and Reconciliation Overlap
# Section: 3.1 Two Reconciliation Workers
# Run on: VM 230
# Script 1 of chapter 3 in this part

venv/bin/python -c '
import json
import sqlite3
import tempfile
import threading
from contextlib import contextmanager
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from unittest.mock import patch

from app.services import firewall_authorization_transport as transport
from app.services.firewall_authorization_outbox import (
    initialize_schema, enqueue_authorization, claim_pending_authorization
)

operation_id = "11111111-1111-4111-8111-111111111111"
digest = "b" * 64
jti = "a" * 64
execution_id = "22222222-2222-4222-8222-222222222222"
barrier = threading.Barrier(2)
lookup_count = 0
lookup_lock = threading.Lock()

with tempfile.TemporaryDirectory(prefix="reconcile-race-") as tmp:
    db_path = str(Path(tmp) / "test.db")
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys=ON")
    conn.execute("CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)")
    conn.execute("INSERT INTO execution_records VALUES (?)", (execution_id,))
    conn.commit()
    conn.execute("BEGIN IMMEDIATE")
    initialize_schema(conn)
    enqueue_authorization(
        conn, operation_id=operation_id, execution_id=execution_id,
        jti=jti, token="test-token", request_digest=digest,
        created_at="2026-12-13T00:00:00Z"
    )
    claim_pending_authorization(
        conn, operation_id=operation_id, request_digest=digest
    )
    conn.commit()
    conn.close()

    @contextmanager
    def isolated_connection():
        c = sqlite3.connect(db_path, timeout=5.0)
        c.row_factory = sqlite3.Row
        c.execute("PRAGMA foreign_keys=ON")
        c.execute("PRAGMA busy_timeout=5000")
        try:
            with c:
                yield c
        finally:
            c.close()

    def fake_lookup(record):
        global lookup_count
        with lookup_lock:
            lookup_count += 1
        barrier.wait(timeout=10)
        return json.dumps({
            "ok": True, "action": "lookup",
            "operation_id": operation_id, "status": "authorized",
            "expires_at": 4102444800, "request_digest": digest,
            "authorization_jti": jti, "mutated": False
        }, sort_keys=True, separators=(",", ":"))

    with patch.object(transport, "_connection", isolated_connection), \
         patch.object(transport, "_lookup_record", side_effect=fake_lookup), \
         patch.object(transport.time, "time", return_value=200):
        with ThreadPoolExecutor(max_workers=2) as pool:
            futures = [
                pool.submit(transport.reconcile_unknown_authorizations)
                for _ in range(2)
            ]
            results = [f.result(timeout=20) for f in futures]

    check = sqlite3.connect(db_path)
    row = check.execute(
        "SELECT status, COUNT(*) OVER() FROM firewall_authorization_outbox WHERE operation_id=?",
        (operation_id,)
    ).fetchone()
    print("WORKER_RESULTS", results)
    print("LOOKUP_COUNT", lookup_count)
    print("FINAL_STATUS", row[0] if row else None)
    print("MATCHING_ROWS", row[1] if row else 0)
    check.close()
'
