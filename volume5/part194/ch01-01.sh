# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 1: The Module That Creates the Table
# Section: 1.1 Creating the Module
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p=Path("app/services/firewall_claim_outbox.py")
if p.exists():
    raise SystemExit("ABORT: target already exists")
source="""import json
import re
import sqlite3
from uuid import UUID


SCHEMA = \"\"\"
CREATE TABLE IF NOT EXISTS firewall_claim_outbox (
    operation_id TEXT PRIMARY KEY,
    request_digest TEXT NOT NULL CHECK(length(request_digest) = 64),
    claim_id TEXT NOT NULL UNIQUE,
    status TEXT NOT NULL CHECK(status IN (
        \"pending\", \"unknown\", \"claimed\", \"recovery_required\"
    )),
    created_at TEXT NOT NULL,
    attempted_at TEXT,
    claimed_at INTEGER,
    lease_expires_at INTEGER,
    response_json TEXT,
    recovery_reason TEXT,
    FOREIGN KEY(operation_id)
        REFERENCES firewall_authorization_outbox(operation_id)
);

CREATE INDEX IF NOT EXISTS idx_firewall_claim_outbox_status
    ON firewall_claim_outbox(status, created_at);
\"\"\"


class FirewallClaimOutboxError(Exception):
    pass


def _valid_uuid(value):
    try:
        return isinstance(value, str) and str(UUID(value)) == value
    except (ValueError, TypeError, AttributeError):
        return False


def _valid_digest(value):
    return isinstance(value, str) and re.fullmatch(r\"[0-9a-f]{64}\", value) is not None


def initialize_schema(conn: sqlite3.Connection) -> None:
    if not isinstance(conn, sqlite3.Connection) or not conn.in_transaction:
        raise FirewallClaimOutboxError(
            \"Claim outbox schema initialization requires an active transaction\"
        )
    savepoint = \"firewall_claim_outbox_init\"
    conn.execute(\"SAVEPOINT \" + savepoint)
    try:
        statement = \"\"
        for line in SCHEMA.splitlines():
            statement += line + \"\\\\n\"
            if sqlite3.complete_statement(statement):
                sql = statement.strip()
                if sql:
                    conn.execute(sql)
                statement = \"\"
        if statement.strip():
            raise FirewallClaimOutboxError(\"Incomplete claim outbox schema\")
        if conn.execute(\"PRAGMA foreign_key_check\").fetchall():
            raise FirewallClaimOutboxError(\"Claim outbox foreign-key violation\")
        conn.execute(\"RELEASE SAVEPOINT \" + savepoint)
    except Exception as exc:
        conn.execute(\"ROLLBACK TO SAVEPOINT \" + savepoint)
        conn.execute(\"RELEASE SAVEPOINT \" + savepoint)
        if isinstance(exc, FirewallClaimOutboxError):
            raise
        raise FirewallClaimOutboxError(\"Claim outbox initialization failed\") from exc


def enqueue_claim(conn, *, operation_id, request_digest, claim_id, created_at):
    \"\"\"Persist a stable claim identity; never commits the caller transaction.\"\"\"
    if not isinstance(conn, sqlite3.Connection) or not conn.in_transaction:
        raise FirewallClaimOutboxError(\"Active caller transaction required\")
    if not _valid_uuid(operation_id) or not _valid_uuid(claim_id):
        raise FirewallClaimOutboxError(\"Invalid operation or claim ID\")
    if not _valid_digest(request_digest):
        raise FirewallClaimOutboxError(\"Invalid request digest\")
    if not isinstance(created_at, str) or not created_at:
        raise FirewallClaimOutboxError(\"Invalid creation timestamp\")
    authorization = conn.execute(
        \"SELECT request_digest, status FROM firewall_authorization_outbox WHERE operation_id = ?\",
        (operation_id,),
    ).fetchone()
    if (authorization is None or authorization[\"request_digest\"] != request_digest
            or authorization[\"status\"] != \"registered\"):
        raise FirewallClaimOutboxError(\"Authorization identity or state conflict\")
    try:
        conn.execute(
            \"INSERT INTO firewall_claim_outbox \"
            \"(operation_id, request_digest, claim_id, status, created_at) \"
            \"VALUES (?, ?, ?, 'pending', ?) ON CONFLICT(operation_id) DO NOTHING\",
            (operation_id, request_digest, claim_id, created_at),
        )
    except sqlite3.IntegrityError as exc:
        raise FirewallClaimOutboxError(\"Claim identity conflict\") from exc
    row = conn.execute(
        \"SELECT operation_id, request_digest, claim_id, status, created_at \"
        \"FROM firewall_claim_outbox WHERE operation_id = ?\", (operation_id,)
    ).fetchone()
    if row is None or tuple(row[k] for k in (
        \"operation_id\", \"request_digest\", \"claim_id\", \"created_at\"
    )) != (operation_id, request_digest, claim_id, created_at):
        raise FirewallClaimOutboxError(\"Conflicting claim already exists\")
    return dict(row)
"""
p.write_text(source, encoding="utf-8")
print("created:", p)
print("bytes:", p.stat().st_size)
'
