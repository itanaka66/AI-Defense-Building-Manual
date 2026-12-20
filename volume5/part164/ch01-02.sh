# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 164 — Chapter 1: Adding Retrieval and Registration Functions to the Outbox
# Section: 1.2 Adding the Functions
# Run on: VM 230
# Script 2 of chapter 1 in this part

cat >> /opt/ai-defense-manager/app/services/firewall_authorization_outbox.py <<'PY'


def get_pending_authorizations(
    conn: sqlite3.Connection,
    *,
    limit: int = 10,
) -> list[dict]:
    """Return pending authorization records for the transport worker."""
    if not isinstance(conn, sqlite3.Connection) or conn.in_transaction:
        raise AuthorizationOutboxError(
            "Pending retrieval requires a connection outside a transaction"
        )
    if type(limit) is not int or not 1 <= limit <= 100:
        raise AuthorizationOutboxError("Invalid pending retrieval limit")

    rows = conn.execute(
        """
        SELECT operation_id, execution_id, jti, token, request_digest,
               status, created_at
        FROM firewall_authorization_outbox
        WHERE status = 'pending'
        ORDER BY created_at, operation_id
        LIMIT ?
        """,
        (limit,),
    ).fetchall()

    return [dict(row) for row in rows]


def mark_authorization_registered(
    conn: sqlite3.Connection,
    *,
    operation_id: str,
    request_digest: str,
    response_json: str,
    registered_at: str,
) -> bool:
    """Atomically mark a pending authorization registered after verification."""
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Registration update requires an active transaction"
        )
    try:
        if str(UUID(operation_id)) != operation_id:
            raise ValueError
    except (ValueError, TypeError, AttributeError) as exc:
        raise AuthorizationOutboxError("Invalid operation ID") from exc

    if (
        not isinstance(request_digest, str)
        or not re.fullmatch(r"[0-9a-f]{64}", request_digest)
    ):
        raise AuthorizationOutboxError("Invalid request digest")

    if (
        not isinstance(response_json, str)
        or not response_json
        or len(response_json.encode("utf-8")) > 4096
    ):
        raise AuthorizationOutboxError("Invalid registration response")

    if not isinstance(registered_at, str) or not registered_at:
        raise AuthorizationOutboxError("Invalid registration timestamp")

    cursor = conn.execute(
        """
        UPDATE firewall_authorization_outbox
        SET status = 'registered',
            registered_at = ?,
            response_json = ?
        WHERE operation_id = ?
          AND request_digest = ?
          AND status = 'pending'
        """,
        (registered_at, response_json, operation_id, request_digest),
    )
    if cursor.rowcount == 1:
        return True

    row = conn.execute(
        """
        SELECT status, request_digest, response_json
        FROM firewall_authorization_outbox
        WHERE operation_id = ?
        """,
        (operation_id,),
    ).fetchone()

    if row is None or row["request_digest"] != request_digest:
        raise AuthorizationOutboxError(
            "Authorization registration identity conflict"
        )

    if row["status"] == "registered" and row["response_json"] == response_json:
        return False

    raise AuthorizationOutboxError(
        "Authorization registration state conflict"
    )
PY
