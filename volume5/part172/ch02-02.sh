# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 172 — Chapter 2: Reconciliation on VM 230
# Section: 2.2 Overwriting with a Different Response
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && venv/bin/python -c '
import json
import sqlite3
import tempfile
from pathlib import Path

from app.services.firewall_authorization_outbox import (
    enqueue_authorization,
    initialize_schema,
    mark_authorization_registered,
    AuthorizationOutboxError,
)

op = "11111111-1111-4111-8111-111111111111"
ex = "22222222-2222-4222-8222-222222222222"
digest = "b" * 64

def response(mutated):
    return json.dumps({
        "ok": True,
        "action": "lookup",
        "operation_id": op,
        "status": "authorized",
        "expires_at": 1797033900,
        "request_digest": digest,
        "mutated": mutated,
    }, sort_keys=True, separators=(",", ":"))

with tempfile.TemporaryDirectory(prefix="outbox-conflict-") as tmp:
    db = str(Path(tmp) / "conflict.db")
    c = sqlite3.connect(db)
    c.row_factory = sqlite3.Row
    c.execute("CREATE TABLE execution_records (execution_id TEXT PRIMARY KEY)")
    c.execute("INSERT INTO execution_records VALUES (?)", (ex,))
    c.commit()
    c.execute("BEGIN IMMEDIATE")
    initialize_schema(c)
    enqueue_authorization(
        c, operation_id=op, execution_id=ex, jti="a"*64,
        token="isolated-test-token", request_digest=digest,
        created_at="2026-12-12T00:00:00Z",
    )
    c.commit()
    c.execute("BEGIN IMMEDIATE")
    c.execute("UPDATE firewall_authorization_outbox SET status=? WHERE operation_id=?", ("unknown", op))
    c.commit()

    first = response(False)
    second = response(True)

    c.execute("BEGIN IMMEDIATE")
    result1 = mark_authorization_registered(
        c, operation_id=op, request_digest=digest,
        response_json=first, registered_at="2026-12-13T00:00:01Z",
    )
    c.commit()

    c.execute("BEGIN IMMEDIATE")
    try:
        mark_authorization_registered(
            c, operation_id=op, request_digest=digest,
            response_json=second, registered_at="2026-12-13T00:00:02Z",
        )
        print("CONFLICT_RESULT UNEXPECTED_ACCEPT")
    except AuthorizationOutboxError as exc:
        print("CONFLICT_RESULT REJECTED", str(exc))
        c.rollback()

    row = c.execute(
        "SELECT status, response_json, registered_at FROM firewall_authorization_outbox WHERE operation_id=?",
        (op,),
    ).fetchone()
    print("FIRST_RESULT", result1)
    print("FINAL_STATUS", row["status"])
    print("ORIGINAL_RESPONSE_PRESERVED", row["response_json"] == first)
    print("ORIGINAL_TIMESTAMP_PRESERVED", row["registered_at"] == "2026-12-13T00:00:01Z")
    c.close()
'
