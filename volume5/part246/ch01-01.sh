# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 246 — Chapter 1: Creating the Module
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && test ! -e app/services/firewall_inspect_evidence_store.py && tmp="app/services/.firewall_inspect_evidence_store.py.tmp.$$" && cat > "$tmp" <<'PY'
import hashlib
import json
import re
import sqlite3
import time
import uuid
from uuid import UUID

from app.services import firewall_inspect_evidence as verifier


SCHEMA = """
CREATE TABLE IF NOT EXISTS firewall_inspect_evidence (
    evidence_id TEXT PRIMARY KEY,
    operation_id TEXT NOT NULL UNIQUE,
    request_digest TEXT NOT NULL CHECK(length(request_digest) = 64),
    claim_id TEXT NOT NULL UNIQUE,
    nonce TEXT NOT NULL CHECK(length(nonce) = 64),
    key_id TEXT NOT NULL,
    issued_at INTEGER NOT NULL,
    raw_response BLOB NOT NULL,
    raw_sha256 TEXT NOT NULL CHECK(length(raw_sha256) = 64),
    verified_payload_json TEXT NOT NULL CHECK(json_valid(verified_payload_json)),
    verified_at INTEGER NOT NULL,
    FOREIGN KEY(operation_id)
        REFERENCES firewall_claim_outbox(operation_id)
);

CREATE INDEX IF NOT EXISTS idx_firewall_inspect_evidence_claim
    ON firewall_inspect_evidence(claim_id);

CREATE TRIGGER IF NOT EXISTS firewall_inspect_evidence_no_update
BEFORE UPDATE ON firewall_inspect_evidence
BEGIN
    SELECT RAISE(ABORT, 'Inspect evidence is immutable');
END;

CREATE TRIGGER IF NOT EXISTS firewall_inspect_evidence_no_delete
BEFORE DELETE ON firewall_inspect_evidence
BEGIN
    SELECT RAISE(ABORT, 'Inspect evidence is immutable');
END;
"""


class FirewallInspectEvidenceStoreError(Exception):
    pass


def _valid_uuid(value):
    try:
        return isinstance(value, str) and str(UUID(value)) == value
    except (ValueError, TypeError, AttributeError):
        return False


def _valid_digest(value):
    return (
        isinstance(value, str)
        and re.fullmatch(r"[0-9a-f]{64}", value) is not None
    )


def _canonical_json(value):
    try:
        return json.dumps(
            value,
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
            allow_nan=False,
        )
    except (TypeError, ValueError, UnicodeError) as exc:
        raise FirewallInspectEvidenceStoreError(
            "Verified payload cannot be serialized"
        ) from exc


def initialize_schema(conn):
    if not isinstance(conn, sqlite3.Connection) or not conn.in_transaction:
        raise FirewallInspectEvidenceStoreError(
            "Active caller transaction required"
        )

    savepoint = "firewall_inspect_evidence_schema_init"
    conn.execute("SAVEPOINT " + savepoint)
    try:
        statement = ""
        for line in SCHEMA.splitlines():
            statement += line + "\n"
            if sqlite3.complete_statement(statement):
                sql = statement.strip()
                if sql:
                    conn.execute(sql)
                statement = ""

        if statement.strip():
            raise FirewallInspectEvidenceStoreError(
                "Incomplete Inspect Evidence schema statement"
            )

        if conn.execute("PRAGMA foreign_key_check").fetchall():
            raise FirewallInspectEvidenceStoreError(
                "Foreign-key violations during Inspect Evidence initialization"
            )

        conn.execute("RELEASE SAVEPOINT " + savepoint)
    except Exception as exc:
        conn.execute("ROLLBACK TO SAVEPOINT " + savepoint)
        conn.execute("RELEASE SAVEPOINT " + savepoint)
        if isinstance(exc, FirewallInspectEvidenceStoreError):
            raise
        raise FirewallInspectEvidenceStoreError(
            "Inspect Evidence schema initialization failed"
        ) from exc


def save_verified_evidence(
    conn,
    *,
    operation_id,
    request_digest,
    claim_id,
    nonce,
    raw_response,
    verified_at=None,
):
    if not isinstance(conn, sqlite3.Connection) or not conn.in_transaction:
        raise FirewallInspectEvidenceStoreError(
            "Active caller transaction required"
        )
    if not _valid_uuid(operation_id) or not _valid_uuid(claim_id):
        raise FirewallInspectEvidenceStoreError("Invalid operation or claim ID")
    if not _valid_digest(request_digest):
        raise FirewallInspectEvidenceStoreError("Invalid request digest")
    if (
        not isinstance(nonce, str)
        or re.fullmatch(r"[0-9a-f]{64}", nonce) is None
    ):
        raise FirewallInspectEvidenceStoreError("Invalid Inspect nonce")
    if (
        not isinstance(raw_response, bytes)
        or not 1 <= len(raw_response) <= verifier.MAX_ENVELOPE_BYTES
    ):
        raise FirewallInspectEvidenceStoreError("Invalid raw Inspect response")

    current = int(time.time()) if verified_at is None else verified_at
    if type(current) is not int or current <= 0:
        raise FirewallInspectEvidenceStoreError("Invalid verification timestamp")

    savepoint = "firewall_inspect_evidence_save"
    conn.execute("SAVEPOINT " + savepoint)
    try:
        claim = conn.execute(
            "SELECT request_digest, claim_id, status, claimed_at, lease_expires_at "
            "FROM firewall_claim_outbox WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()

        if (
            claim is None
            or claim["request_digest"] != request_digest
            or claim["claim_id"] != claim_id
            or claim["status"] != "claimed"
            or type(claim["claimed_at"]) is not int
            or type(claim["lease_expires_at"]) is not int
            or claim["claimed_at"] > current
            or claim["lease_expires_at"] <= current
        ):
            raise FirewallInspectEvidenceStoreError(
                "Claim identity or lease is not valid"
            )

        authorization = conn.execute(
            "SELECT request_digest, status "
            "FROM firewall_authorization_outbox WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()

        if (
            authorization is None
            or authorization["request_digest"] != request_digest
            or authorization["status"] != "registered"
        ):
            raise FirewallInspectEvidenceStoreError(
                "Authorization identity or state is not valid"
            )

        try:
            payload = verifier.verify_inspect_json(
                raw_response,
                operation_id=operation_id,
                request_digest=request_digest,
                claim_id=claim_id,
                nonce=nonce,
                now=current,
            )
        except verifier.FirewallInspectEvidenceError as exc:
            raise FirewallInspectEvidenceStoreError(
                "Inspect evidence verification failed"
            ) from exc

        evidence_id = str(uuid.uuid4())
        raw_sha256 = hashlib.sha256(raw_response).hexdigest()
        payload_json = _canonical_json(payload)

        conn.execute(
            """
            INSERT INTO firewall_inspect_evidence (
                evidence_id, operation_id, request_digest, claim_id,
                nonce, key_id, issued_at, raw_response, raw_sha256,
                verified_payload_json, verified_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                evidence_id,
                operation_id,
                request_digest,
                claim_id,
                nonce,
                verifier.EXPECTED_KEY_ID,
                payload["issued_at"],
                sqlite3.Binary(raw_response),
                raw_sha256,
                payload_json,
                current,
            ),
        )

        row = conn.execute(
            "SELECT * FROM firewall_inspect_evidence WHERE evidence_id = ?",
            (evidence_id,),
        ).fetchone()

        if row is None:
            raise FirewallInspectEvidenceStoreError(
                "Persisted Inspect Evidence could not be read back"
            )

        conn.execute("RELEASE SAVEPOINT " + savepoint)
        return dict(row)

    except Exception as exc:
        conn.execute("ROLLBACK TO SAVEPOINT " + savepoint)
        conn.execute("RELEASE SAVEPOINT " + savepoint)
        if isinstance(exc, FirewallInspectEvidenceStoreError):
            raise
        raise FirewallInspectEvidenceStoreError(
            "Inspect Evidence persistence failed"
        ) from exc


def get_evidence_for_execution(
    conn,
    *,
    operation_id,
    request_digest,
    claim_id,
):
    if not isinstance(conn, sqlite3.Connection):
        raise FirewallInspectEvidenceStoreError("Invalid database connection")
    if not _valid_uuid(operation_id) or not _valid_uuid(claim_id):
        raise FirewallInspectEvidenceStoreError("Invalid evidence identity")
    if not _valid_digest(request_digest):
        raise FirewallInspectEvidenceStoreError("Invalid request digest")

    row = conn.execute(
        """
        SELECT * FROM firewall_inspect_evidence
        WHERE operation_id = ? AND request_digest = ? AND claim_id = ?
        """,
        (operation_id, request_digest, claim_id),
    ).fetchone()

    if row is None:
        raise FirewallInspectEvidenceStoreError("Inspect Evidence not found")
    return dict(row)


def verify_stored_evidence(
    conn,
    *,
    operation_id,
    request_digest,
    claim_id,
    now=None,
):
    row = get_evidence_for_execution(
        conn,
        operation_id=operation_id,
        request_digest=request_digest,
        claim_id=claim_id,
    )

    raw_response = row["raw_response"]
    if not isinstance(raw_response, bytes):
        raw_response = bytes(raw_response)

    if hashlib.sha256(raw_response).hexdigest() != row["raw_sha256"]:
        raise FirewallInspectEvidenceStoreError(
            "Stored Inspect Evidence hash mismatch"
        )

    if (
        row["key_id"] != verifier.EXPECTED_KEY_ID
        or not isinstance(row["nonce"], str)
        or not re.fullmatch(r"[0-9a-f]{64}", row["nonce"])
    ):
        raise FirewallInspectEvidenceStoreError(
            "Stored Inspect Evidence metadata mismatch"
        )

    current = int(time.time()) if now is None else now
    if type(current) is not int:
        raise FirewallInspectEvidenceStoreError(
            "Invalid evidence verification time"
        )

    try:
        payload = verifier.verify_inspect_json(
            raw_response,
            operation_id=operation_id,
            request_digest=request_digest,
            claim_id=claim_id,
            nonce=row["nonce"],
            now=current,
        )
    except verifier.FirewallInspectEvidenceError as exc:
        raise FirewallInspectEvidenceStoreError(
            "Stored Inspect Evidence re-verification failed"
        ) from exc

    if (
        payload.get("issued_at") != row["issued_at"]
        or _canonical_json(payload) != row["verified_payload_json"]
    ):
        raise FirewallInspectEvidenceStoreError(
            "Stored Inspect Evidence payload mismatch"
        )

    return payload
PY
&& python3 - "$tmp" <<'PY'
import ast
import os
import sys
from pathlib import Path

temporary = Path(sys.argv[1])
target = Path("app/services/firewall_inspect_evidence_store.py")
source = temporary.read_text(encoding="utf-8")
ast.parse(source, filename=str(target))
compile(source, str(target), "exec")
os.replace(temporary, target)
print("AST_PARSE_PASS")
print("COMPILE_PASS")
print("CREATED", target)
print("LINES", len(source.splitlines()))
PY
