# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 157 — Chapter 2: The Recording Module
# Section: 2.2 Writing the Module
# Run on: LXC401
# Script 1 of chapter 2 in this part

cat > /usr/local/libexec/firewall_authorization_db.py <<'PY'
#!/usr/bin/python3
import hashlib
import json
import os
import sqlite3
import time

from firewall_authorization import FIELDS, canonical_json

DB_PATH = "/var/lib/firewall-executor/state.db"
ACTOR = "vm230-ai-defense-manager"


class AuthorizationRegistrationError(Exception):
    pass


def register_authorization(payload, now=None):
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
        connection.execute("PRAGMA foreign_keys=ON")
        connection.execute("PRAGMA busy_timeout=5000")
        connection.execute("BEGIN IMMEDIATE")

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

    except sqlite3.IntegrityError as exc:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise AuthorizationRegistrationError(
            "duplicate_or_conflicting_authorization"
        ) from exc
    except Exception:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise
    finally:
        connection.close()
PY
chown root:root /usr/local/libexec/firewall_authorization_db.py
chmod 600 /usr/local/libexec/firewall_authorization_db.py
python3 -c 'compile(open("/usr/local/libexec/firewall_authorization_db.py","rb").read(),"/usr/local/libexec/firewall_authorization_db.py","exec"); print("DB_MODULE_SYNTAX_OK")'
