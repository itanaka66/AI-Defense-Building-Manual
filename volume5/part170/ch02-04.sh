# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 2: The Query Process
# Section: 2.4 The Reconciliation Process
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()

assert "    get_unknown_authorizations,\n" not in s
assert "def reconcile_unknown_authorizations(" not in s
assert s.endswith("\n")

s = s.replace(
    "    get_pending_authorizations,\n",
    "    get_pending_authorizations,\n    get_unknown_authorizations,\n",
    1,
)

s += '''

def reconcile_unknown_authorizations(*, limit: int = 10) -> dict:
    """Reconcile uncertain authorizations using read-only remote lookup only."""
    with _connection() as conn:
        records = get_unknown_authorizations(conn, limit=limit)

    registered = 0
    unknown = 0
    failed = 0

    for record in records:
        operation_id = record["operation_id"]
        request_digest = record["request_digest"]

        try:
            response_json = _lookup_record(record)
            response = json.loads(response_json)

            # Never register a remote authorization whose expiry has passed.
            if response["expires_at"] <= int(time.time()):
                unknown += 1
                failed += 1
                continue

            registered_at = datetime.now(timezone.utc).isoformat()
            with _connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                mark_authorization_registered(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    response_json=response_json,
                    registered_at=registered_at,
                )
                conn.commit()
            registered += 1

        except (
            FirewallAuthorizationTransportError,
            AuthorizationOutboxError,
            sqlite3.Error,
            OSError,
            KeyError,
            TypeError,
            ValueError,
        ):
            # A failed or inconclusive lookup must remain unknown.
            unknown += 1
            failed += 1

    return {
        "selected": len(records),
        "registered": registered,
        "unknown": unknown,
        "failed": failed,
    }
'''

compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: conservative unknown authorization reconciliation added")
PY
