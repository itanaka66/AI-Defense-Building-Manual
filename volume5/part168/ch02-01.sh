# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 2: Taking Before Sending
# Section: 2.1 The Taking Function
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_outbox.py")
s = p.read_text()

anchor = '''def mark_authorization_expired(
'''
insert = '''def claim_pending_authorization(
    conn: sqlite3.Connection,
    *,
    operation_id: str,
    request_digest: str,
) -> dict:
    """Atomically move one pending authorization to unknown before transport."""
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Authorization claim requires an active transaction"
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

    cursor = conn.execute(
        """
        UPDATE firewall_authorization_outbox
        SET status = 'unknown'
        WHERE operation_id = ?
          AND request_digest = ?
          AND status = 'pending'
        """,
        (operation_id, request_digest),
    )
    if cursor.rowcount != 1:
        raise AuthorizationOutboxError(
            "Authorization claim state conflict"
        )

    row = conn.execute(
        """
        SELECT operation_id, execution_id, jti, token, request_digest,
               status, created_at
        FROM firewall_authorization_outbox
        WHERE operation_id = ?
        """,
        (operation_id,),
    ).fetchone()

    if row is None or row["status"] != "unknown":
        raise AuthorizationOutboxError(
            "Claimed authorization could not be retrieved"
        )

    return dict(row)


'''
assert s.count(anchor) == 1
s = s.replace(anchor, insert + anchor)
p.write_text(s)
print("UPDATED: atomic pending-to-unknown claim function added")
PY
