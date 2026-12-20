# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 249 — Chapter 2: The Worker
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/firewall_claim_transport.py")
source = path.read_text(encoding="utf-8")

import_anchor = """from app.services.firewall_claim_outbox import (
    claim_pending,
    get_pending_claims,
    get_unknown_claims,
    mark_claimed,
)
"""
import_replacement = import_anchor + """from app.services.firewall_inspect_attempt import (
    fail_attempt,
    start_attempt,
    succeed_attempt,
)
from app.services.firewall_inspect_evidence_store import save_verified_evidence
"""

if source.count(import_anchor) != 1:
    raise SystemExit("REFUSED: import anchor count mismatch")

if "def inspect_claimed_without_evidence(" in source:
    raise SystemExit("REFUSED: worker already exists")

worker = '''

def inspect_claimed_without_evidence(*, limit=10, db_path=None):
    """Inspect eligible claims once; persist signed evidence without retry."""
    if type(limit) is not int or not 1 <= limit <= 100:
        raise FirewallClaimTransportError("Invalid Inspect limit")

    now = int(time.time())
    with _db_connection(db_path) as conn:
        records = conn.execute(
            """
            SELECT
                c.operation_id,
                c.request_digest,
                c.claim_id,
                c.status AS claim_status,
                c.claimed_at,
                c.lease_expires_at,
                a.request_digest AS authorization_digest,
                a.status AS authorization_status,
                e.operation_id AS evidence_operation_id,
                t.status AS attempt_status
            FROM firewall_claim_outbox AS c
            LEFT JOIN firewall_authorization_outbox AS a
                ON a.operation_id = c.operation_id
            LEFT JOIN firewall_inspect_evidence AS e
                ON e.operation_id = c.operation_id
            LEFT JOIN firewall_inspect_attempts AS t
                ON t.operation_id = c.operation_id
            WHERE c.status = 'claimed'
            ORDER BY c.claimed_at, c.operation_id
            LIMIT ?
            """,
            (limit,),
        ).fetchall()

    result = {
        "selected": len(records),
        "attempted": 0,
        "succeeded": 0,
        "failed": 0,
        "expired": 0,
        "blocked": 0,
        "unknown": 0,
    }

    for row in records:
        record = {
            "operation_id": row["operation_id"],
            "request_digest": row["request_digest"],
            "claim_id": row["claim_id"],
        }

        if (
            row["authorization_status"] != "registered"
            or row["authorization_digest"] != row["request_digest"]
        ):
            result["blocked"] += 1
            continue

        if (
            type(row["claimed_at"]) is not int
            or type(row["lease_expires_at"]) is not int
            or row["claimed_at"] > now
            or row["lease_expires_at"] <= now
        ):
            result["expired"] += 1
            continue

        if (
            row["evidence_operation_id"] is not None
            or row["attempt_status"] is not None
        ):
            result["blocked"] += 1
            continue

        operation_id = record["operation_id"]
        request_digest = record["request_digest"]
        claim_id = record["claim_id"]
        started_at = int(time.time())

        try:
            with _db_connection(db_path) as conn:
                conn.execute("BEGIN IMMEDIATE")
                authorization = conn.execute(
                    """
                    SELECT request_digest, status
                    FROM firewall_authorization_outbox
                    WHERE operation_id = ?
                    """,
                    (operation_id,),
                ).fetchone()
                if (
                    authorization is None
                    or authorization["request_digest"] != request_digest
                    or authorization["status"] != "registered"
                ):
                    conn.rollback()
                    result["blocked"] += 1
                    continue

                start_attempt(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    claim_id=claim_id,
                    started_at=started_at,
                )
                conn.commit()
        except Exception:
            result["blocked"] += 1
            continue

        result["attempted"] += 1

        try:
            inspected = inspect_claim_record(record)
        except Exception:
            try:
                with _db_connection(db_path) as conn:
                    conn.execute("BEGIN IMMEDIATE")
                    fail_attempt(
                        conn,
                        operation_id=operation_id,
                        request_digest=request_digest,
                        claim_id=claim_id,
                        completed_at=max(int(time.time()), started_at),
                        failure_code="inspect_failed",
                    )
                    conn.commit()
                result["failed"] += 1
            except Exception:
                result["unknown"] += 1
            continue

        try:
            with _db_connection(db_path) as conn:
                conn.execute("BEGIN IMMEDIATE")
                save_verified_evidence(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    claim_id=claim_id,
                    nonce=inspected["nonce"],
                    raw_response=inspected["raw_response"],
                )
                succeed_attempt(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    claim_id=claim_id,
                    completed_at=max(int(time.time()), started_at),
                )
                conn.commit()
            result["succeeded"] += 1
        except Exception:
            try:
                with _db_connection(db_path) as conn:
                    conn.execute("BEGIN IMMEDIATE")
                    fail_attempt(
                        conn,
                        operation_id=operation_id,
                        request_digest=request_digest,
                        claim_id=claim_id,
                        completed_at=max(int(time.time()), started_at),
                        failure_code="evidence_persistence_failed",
                    )
                    conn.commit()
                result["failed"] += 1
            except Exception:
                result["unknown"] += 1

    return result
'''

updated = source.replace(import_anchor, import_replacement, 1) + worker
ast.parse(updated, filename=str(path))

backup = path.with_name(path.name + ".bak-inspect-worker")
if backup.exists():
    raise SystemExit(f"REFUSED: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temporary = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.chmod(temporary, path.stat().st_mode & 0o777)
    os.replace(temporary, path)
except Exception:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

ast.parse(path.read_text(encoding="utf-8"), filename=str(path))
print("BACKUP_CREATED", backup.name)
print("INSPECT_WORKER_ADDED")
print("AST_PARSE_PASS")
print("LINES", len(path.read_text(encoding="utf-8").splitlines()))
PY
