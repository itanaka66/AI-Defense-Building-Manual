# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 1: Making Recording Idempotent
# Section: 1.2 Replacing the Recording Function
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall_authorization_db.py")
s = p.read_text()
marker = "def register_authorization(payload, now=None):\n"
assert s.count(marker) == 1

new_function = '''def register_authorization(payload, now=None):
    if os.geteuid() != 0:
        raise AuthorizationRegistrationError("root_required")

    if not isinstance(payload, dict) or set(payload) != FIELDS | {
        "effective_expires_at"
    }:
        raise AuthorizationRegistrationError("invalid_verified_payload")

    current = int(time.time()) if now is None else now
    if type(current) is not int:
        raise AuthorizationRegistrationError("invalid_registration_time")

    expires_at = payload["effective_expires_at"]
    if type(expires_at) is not int or expires_at <= current:
        raise AuthorizationRegistrationError("authorization_expired")

    signed_payload = {key: payload[key] for key in FIELDS}
    digest = hashlib.sha256(canonical_json(signed_payload)).hexdigest()

    details = json.dumps(
        {
            "authorization_jti": payload["jti"],
            "request_digest": digest,
            "ip": payload["ip"],
            "expires_at": expires_at,
            "approval_id": payload["approval_id"],
            "audit_id": payload["audit_id"],
        },
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=True,
    )

    connection = sqlite3.connect(
        DB_PATH, timeout=5, isolation_level=None
    )
    try:
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys=ON")
        connection.execute("PRAGMA busy_timeout=5000")
        connection.execute("BEGIN IMMEDIATE")

        existing = connection.execute(
            """
            SELECT operation_id, ip, expires_at, status,
                   approval_id, audit_id, request_digest, authorization_jti
            FROM operations
            WHERE operation_id = ?
            """,
            (payload["operation_id"],),
        ).fetchone()

        if existing is not None:
            matches = (
                existing["request_digest"] == digest
                and existing["authorization_jti"] == payload["jti"]
                and existing["ip"] == payload["ip"]
                and existing["approval_id"] == payload["approval_id"]
                and existing["audit_id"] == payload["audit_id"]
            )
            if not matches:
                raise AuthorizationRegistrationError(
                    "operation_id_conflict"
                )

            connection.execute("COMMIT")
            return {
                "operation_id": existing["operation_id"],
                "status": existing["status"],
                "expires_at": existing["expires_at"],
                "request_digest": existing["request_digest"],
            }

        reused = connection.execute(
            """
            SELECT operation_id FROM operations
            WHERE authorization_jti = ? OR request_digest = ?
            LIMIT 1
            """,
            (payload["jti"], digest),
        ).fetchone()
        if reused is not None:
            raise AuthorizationRegistrationError(
                "authorization_replay_conflict"
            )

        connection.execute(
            """
            INSERT INTO operations (
                operation_id, ip, created_at, expires_at, status,
                approval_id, audit_id, request_digest, authorization_jti
            ) VALUES (?, ?, ?, ?, 'authorized', ?, ?, ?, ?)
            """,
            (
                payload["operation_id"],
                payload["ip"],
                current,
                expires_at,
                payload["approval_id"],
                payload["audit_id"],
                digest,
                payload["jti"],
            ),
        )

        connection.execute(
            """
            INSERT INTO audit_events (
                operation_id, event_type, event_at, actor, details_json
            ) VALUES (?, 'authorization_registered', ?, ?, ?)
            """,
            (
                payload["operation_id"],
                current,
                ACTOR,
                details,
            ),
        )

        connection.execute("COMMIT")
        return {
            "operation_id": payload["operation_id"],
            "status": "authorized",
            "expires_at": expires_at,
            "request_digest": digest,
        }

    except AuthorizationRegistrationError:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise
    except sqlite3.IntegrityError as exc:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        if exc.sqlite_errorcode in (
            sqlite3.SQLITE_CONSTRAINT_UNIQUE,
            sqlite3.SQLITE_CONSTRAINT_PRIMARYKEY,
        ):
            raise AuthorizationRegistrationError(
                "duplicate_or_conflicting_authorization"
            ) from exc
        raise AuthorizationRegistrationError(
            "database_integrity_error"
        ) from exc
    except Exception:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise
    finally:
        connection.close()
'''

p.write_text(s[:s.index(marker)] + new_function)
PY
