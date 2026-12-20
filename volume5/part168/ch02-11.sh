# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 2: Taking Before Sending
# Section: 2.4 When It Expires While unknown
# Run on: VM 230
# Script 11 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_outbox.py"); s=p.read_text(); anchor="def mark_authorization_expired(\n"; insert="""def mark_unknown_authorization_expired(
    conn: sqlite3.Connection,
    *,
    operation_id: str,
    request_digest: str,
) -> bool:
    if not conn.in_transaction:
        raise AuthorizationOutboxError("Expiry update requires an active transaction")
    try:
        if str(UUID(operation_id)) != operation_id:
            raise ValueError
    except (ValueError, TypeError, AttributeError) as exc:
        raise AuthorizationOutboxError("Invalid operation ID") from exc
    if not isinstance(request_digest, str) or not re.fullmatch(r"[0-9a-f]{64}", request_digest):
        raise AuthorizationOutboxError("Invalid request digest")
    cursor = conn.execute(
        "UPDATE firewall_authorization_outbox SET status = '\''expired'\'' WHERE operation_id = ? AND request_digest = ? AND status = '\''unknown'\''",
        (operation_id, request_digest),
    )
    if cursor.rowcount == 1:
        return True
    row = conn.execute(
        "SELECT status, request_digest FROM firewall_authorization_outbox WHERE operation_id = ?",
        (operation_id,),
    ).fetchone()
    if row is None or row["request_digest"] != request_digest:
        raise AuthorizationOutboxError("Authorization expiry identity conflict")
    if row["status"] == "expired":
        return False
    raise AuthorizationOutboxError("Authorization expiry state conflict")


"""; assert s.count(anchor)==1; p.write_text(s.replace(anchor,insert+anchor)); print("UPDATED: dedicated unknown-to-expired transition added")'
