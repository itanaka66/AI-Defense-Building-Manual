# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 160 — Chapter 1: The Outbox Module
# Section: 1.2 Writing the Module
# Run on: VM 230
# Script 2 of chapter 1 in this part

cat > /opt/ai-defense-manager/app/services/firewall_authorization_outbox.py <<'PY'
import re
import sqlite3
from uuid import UUID


SCHEMA = """
CREATE TABLE IF NOT EXISTS firewall_authorization_outbox (
    operation_id TEXT PRIMARY KEY,
    execution_id TEXT NOT NULL UNIQUE,
    jti TEXT NOT NULL UNIQUE,
    token TEXT NOT NULL,
    request_digest TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK(status IN ('pending', 'registered')),
    created_at TEXT NOT NULL,
    registered_at TEXT,
    response_json TEXT,
    FOREIGN KEY(execution_id)
        REFERENCES execution_records(execution_id)
);

CREATE INDEX IF NOT EXISTS idx_firewall_authorization_outbox_status
    ON firewall_authorization_outbox(status, created_at);
"""


class AuthorizationOutboxError(Exception):
    pass


def initialize_schema(conn: sqlite3.Connection) -> None:
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Outbox schema initialization requires an active transaction"
        )
    conn.executescript(SCHEMA)


def enqueue_authorization(
    conn: sqlite3.Connection,
    *,
    operation_id: str,
    execution_id: str,
    jti: str,
    token: str,
    request_digest: str,
    created_at: str,
) -> dict:
    """Persist an exact signed token without committing the caller transaction."""
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Outbox enqueue requires an active caller-owned transaction"
        )

    try:
        if str(UUID(operation_id)) != operation_id:
            raise ValueError
        if str(UUID(execution_id)) != execution_id:
            raise ValueError
    except (ValueError, TypeError, AttributeError) as exc:
        raise AuthorizationOutboxError("Invalid operation or execution ID") from exc

    if not isinstance(jti, str) or not re.fullmatch(r"[0-9a-f]{64}", jti):
        raise AuthorizationOutboxError("Invalid authorization JTI")

    if (
        not isinstance(request_digest, str)
        or not re.fullmatch(r"[0-9a-f]{64}", request_digest)
    ):
        raise AuthorizationOutboxError("Invalid request digest")

    if not isinstance(token, str) or not token or len(token.encode("utf-8")) > 4096:
        raise AuthorizationOutboxError("Invalid authorization token")

    if not isinstance(created_at, str) or not created_at:
        raise AuthorizationOutboxError("Invalid creation timestamp")

    try:
        conn.execute(
            """
            INSERT INTO firewall_authorization_outbox
                (operation_id, execution_id, jti, token,
                 request_digest, status, created_at)
            VALUES (?, ?, ?, ?, ?, 'pending', ?)
            ON CONFLICT(operation_id) DO NOTHING
            """,
            (
                operation_id,
                execution_id,
                jti,
                token,
                request_digest,
                created_at,
            ),
        )
    except sqlite3.IntegrityError as exc:
        raise AuthorizationOutboxError(
            "Authorization outbox identity conflict"
        ) from exc

    row = conn.execute(
        """
        SELECT operation_id, execution_id, jti, token,
               request_digest, status, created_at
        FROM firewall_authorization_outbox
        WHERE operation_id = ?
        """,
        (operation_id,),
    ).fetchone()

    if row is None:
        raise AuthorizationOutboxError("Outbox record could not be retrieved")

    expected = (
        operation_id,
        execution_id,
        jti,
        token,
        request_digest,
        created_at,
    )
    actual = (
        row["operation_id"],
        row["execution_id"],
        row["jti"],
        row["token"],
        row["request_digest"],
        row["created_at"],
    )
    if actual != expected:
        raise AuthorizationOutboxError(
            "Conflicting authorization for existing operation"
        )

    return {
        "operation_id": row["operation_id"],
        "execution_id": row["execution_id"],
        "jti": row["jti"],
        "status": row["status"],
        "request_digest": row["request_digest"],
    }
PY
