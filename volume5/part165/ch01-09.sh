# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 165 — Chapter 1: Adding expired to the Outbox
# Section: 1.5 A Function That Marks Expiry
# Run on: VM 230
# Script 9 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_outbox.py")
s = p.read_text()
marker = '\n\ndef mark_authorization_registered('
assert s.count(marker) == 1, "Expected exactly one registration function"

new_function = '''

def mark_authorization_expired(
    conn: sqlite3.Connection,
    *,
    operation_id: str,
    request_digest: str,
) -> bool:
    """Atomically stop retrying a pending authorization whose token expired."""
    if not conn.in_transaction:
        raise AuthorizationOutboxError(
            "Expiry update requires an active transaction"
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
        SET status = 'expired'
        WHERE operation_id = ?
          AND request_digest = ?
          AND status = 'pending'
        """,
        (operation_id, request_digest),
    )
    if cursor.rowcount == 1:
        return True

    row = conn.execute(
        """
        SELECT status, request_digest
        FROM firewall_authorization_outbox
        WHERE operation_id = ?
        """,
        (operation_id,),
    ).fetchone()

    if row is None or row["request_digest"] != request_digest:
        raise AuthorizationOutboxError(
            "Authorization expiry identity conflict"
        )

    if row["status"] == "expired":
        return False

    raise AuthorizationOutboxError(
        "Authorization expiry state conflict"
    )
'''

s = s.replace(marker, new_function + marker, 1)
p.write_text(s)
print("Expiry transition function added.")
PY
