# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 2: The Query Process
# Section: 2.3 Taking Out unknown Authorizations
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_outbox.py")
s = p.read_text()

anchor = "\ndef claim_pending_authorization(\n"
assert s.count(anchor) == 1
assert "def get_unknown_authorizations(" not in s

block = '''

def get_unknown_authorizations(
    conn: sqlite3.Connection,
    *,
    limit: int = 10,
) -> list[dict]:
    """Read uncertain authorizations without changing their state."""
    if not isinstance(conn, sqlite3.Connection) or conn.in_transaction:
        raise AuthorizationOutboxError(
            "Unknown retrieval requires a connection outside a transaction"
        )
    if type(limit) is not int or not 1 <= limit <= 100:
        raise AuthorizationOutboxError("Invalid unknown retrieval limit")

    rows = conn.execute(
        """
        SELECT operation_id, execution_id, jti, token, request_digest,
               status, created_at
        FROM firewall_authorization_outbox
        WHERE status = 'unknown'
        ORDER BY created_at, operation_id
        LIMIT ?
        """,
        (limit,),
    ).fetchall()

    return [dict(row) for row in rows]
'''

s = s.replace(anchor, block + anchor, 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: read-only unknown authorization retrieval added")
PY
