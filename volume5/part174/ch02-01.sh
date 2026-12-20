# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 174 — Chapter 2: Authorizations That Expired on LXC401
# Section: 2.1 Fixing the Reconciliation Process
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
import shutil
p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()
backup = p.with_name(p.name + ".pre-remote-expiry-state")
if backup.exists():
    raise SystemExit(f"BACKUP_ALREADY_EXISTS: {backup}")
shutil.copy2(p, backup)
start = s.index("def reconcile_unknown_authorizations(")
old = s[start:]
expected = """def reconcile_unknown_authorizations(*, limit: int = 10) -> dict:
    \\"\\"\\"Reconcile uncertain authorizations using read-only remote lookup only.\\"\\"\\"
    with _connection() as conn:
        records = get_unknown_authorizations(conn, limit=limit)

    registered = 0
    unknown = 0
    failed = 0

    for record in records:
        operation_id = record["operation_id"]
        request_digest = record["request_digest"]

        try:
            expected_block_expiry = _token_block_expiry(record["token"])
            response_json = _lookup_record(record)
            response = json.loads(response_json)

            # Require the remote record to retain the exact signed block expiry.
            if response["expires_at"] != expected_block_expiry:
                raise FirewallAuthorizationTransportError(
                    "Remote authorization expiry does not match signed token"
                )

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
"""
if old != expected:
    raise SystemExit("FUNCTION_TEXT_MISMATCH: no source changes made")
new = expected.replace(
    "    registered = 0\\n    unknown = 0",
    "    registered = 0\\n    expired = 0\\n    unknown = 0",
).replace(
    """            # Never register a remote authorization whose expiry has passed.
            if response["expires_at"] <= int(time.time()):
                unknown += 1
                failed += 1
                continue
""",
    """            remote_status = response["status"]
            now = int(time.time())

            if remote_status == "expired":
                if response["expires_at"] > now:
                    raise FirewallAuthorizationTransportError(
                        "Remote authorization is expired before its signed expiry"
                    )
                with _connection() as conn:
                    conn.execute("BEGIN IMMEDIATE")
                    mark_unknown_authorization_expired(
                        conn,
                        operation_id=operation_id,
                        request_digest=request_digest,
                    )
                    conn.commit()
                expired += 1
                continue

            if remote_status != "authorized":
                raise FirewallAuthorizationTransportError(
                    "Remote authorization has an unexpected status"
                )

            # An authorized record past expiry is not proof of remote expiry.
            if response["expires_at"] <= now:
                unknown += 1
                failed += 1
                continue
""",
).replace(
    '        "registered": registered,\\n        "unknown": unknown,',
    '        "registered": registered,\\n        "expired": expired,\\n        "unknown": unknown,',
)
if new == expected:
    raise SystemExit("PATCH_NOT_APPLIED")
p.write_text(s[:start] + new)
print("PATCH_APPLIED")
print(f"BACKUP: {backup}")
'
