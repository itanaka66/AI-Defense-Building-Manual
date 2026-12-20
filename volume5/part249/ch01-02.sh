# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 249 — Chapter 1: The Attempt Record
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import py_compile
import sqlite3
import tempfile
from pathlib import Path

from app.services import firewall_inspect_attempt as attempt

source = Path("app/services/firewall_inspect_attempt.py")
py_compile.compile(str(source), doraise=True)
print("COMPILE_PASS")

with tempfile.TemporaryDirectory() as directory:
    db = Path(directory) / "attempt-test.db"
    conn = sqlite3.connect(db)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript("""
        CREATE TABLE firewall_claim_outbox (
            operation_id TEXT PRIMARY KEY,
            request_digest TEXT NOT NULL,
            claim_id TEXT NOT NULL,
            status TEXT NOT NULL,
            claimed_at INTEGER,
            lease_expires_at INTEGER
        );
        CREATE TABLE firewall_inspect_evidence (
            operation_id TEXT PRIMARY KEY,
            request_digest TEXT NOT NULL,
            claim_id TEXT NOT NULL
        );
    """)
    conn.execute("BEGIN IMMEDIATE")
    attempt.initialize_schema(conn)
    conn.execute(
        "INSERT INTO firewall_claim_outbox VALUES (?, ?, ?, 'claimed', ?, ?)",
        (
            "11111111-1111-4111-8111-111111111111",
            "a" * 64,
            "22222222-2222-4222-8222-222222222222",
            2000000000,
            2000000030,
        ),
    )
    conn.commit()

    identity = {
        "operation_id": "11111111-1111-4111-8111-111111111111",
        "request_digest": "a" * 64,
        "claim_id": "22222222-2222-4222-8222-222222222222",
    }

    conn.execute("BEGIN IMMEDIATE")
    attempt.start_attempt(
        conn, **identity, started_at=2000000001
    )
    conn.commit()
    print("START_ATTEMPT_PASS")

    try:
        conn.execute("BEGIN IMMEDIATE")
        attempt.start_attempt(
            conn, **identity, started_at=2000000002
        )
    except attempt.FirewallInspectAttemptError:
        conn.rollback()
        print("DUPLICATE_START_REJECT_PASS")
    else:
        conn.rollback()
        raise AssertionError("Duplicate attempt was accepted")

    try:
        conn.execute("BEGIN IMMEDIATE")
        attempt.succeed_attempt(
            conn, **identity, completed_at=2000000002
        )
    except attempt.FirewallInspectAttemptError:
        conn.rollback()
        print("SUCCESS_WITHOUT_EVIDENCE_REJECT_PASS")
    else:
        conn.rollback()
        raise AssertionError("Success without evidence was accepted")

    conn.execute("BEGIN IMMEDIATE")
    result = attempt.fail_attempt(
        conn,
        **identity,
        completed_at=2000000002,
        failure_code="inspect_transport_failed",
    )
    conn.commit()
    assert result["status"] == "failed"
    print("FAIL_TRANSITION_PASS")

    try:
        conn.execute("BEGIN IMMEDIATE")
        attempt.start_attempt(
            conn, **identity, started_at=2000000003
        )
    except attempt.FirewallInspectAttemptError:
        conn.rollback()
        print("FAILED_ATTEMPT_RETRY_REJECT_PASS")
    else:
        conn.rollback()
        raise AssertionError("Failed attempt was retried")

    conn.close()

print("ATTEMPT_UNIT_SMOKE_PASS")
PY
