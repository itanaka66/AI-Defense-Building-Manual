# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 187 — Chapter 2: The Claiming Function
# Run on: LXC401
# Script 1 of chapter 2 in this part

cp -a /usr/local/libexec/firewall_authorization_db.py /usr/local/libexec/firewall_authorization_db.py.pre-claim-implementation && cat >> /usr/local/libexec/firewall_authorization_db.py <<'PY'


def claim_execution(operation_id, request_digest, claim_id, lease_seconds=30, now=None):
    """Create a permanent exclusive claim; an expired lease is never reusable."""
    if os.geteuid() != 0:
        raise AuthorizationRegistrationError("root_required")

    for value, field in ((operation_id, "operation_id"), (claim_id, "claim_id")):
        if not isinstance(value, str):
            raise AuthorizationRegistrationError(f"invalid_{field}")
        try:
            parsed = uuid.UUID(value)
        except (ValueError, AttributeError, TypeError):
            raise AuthorizationRegistrationError(f"invalid_{field}")
        if str(parsed) != value:
            raise AuthorizationRegistrationError(f"invalid_{field}")

    if not isinstance(request_digest, str) or re.fullmatch(r"[0-9a-f]{64}", request_digest) is None:
        raise AuthorizationRegistrationError("invalid_request_digest")
    if type(lease_seconds) is not int or not 1 <= lease_seconds <= 60:
        raise AuthorizationRegistrationError("invalid_lease_seconds")

    current = int(time.time()) if now is None else now
    if type(current) is not int:
        raise AuthorizationRegistrationError("invalid_claim_time")

    connection = sqlite3.connect(DB_PATH, timeout=5, isolation_level=None)
    try:
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA foreign_keys=ON")
        connection.execute("PRAGMA busy_timeout=5000")
        connection.execute("BEGIN IMMEDIATE")
        connection.execute("""
            CREATE TABLE IF NOT EXISTS execution_claims (
                operation_id TEXT PRIMARY KEY REFERENCES operations(operation_id),
                claim_id TEXT NOT NULL UNIQUE,
                request_digest TEXT NOT NULL,
                claimed_at INTEGER NOT NULL,
                lease_expires_at INTEGER NOT NULL,
                CHECK(lease_expires_at > claimed_at)
            )
        """)

        operation = connection.execute(
            "SELECT status, expires_at, request_digest FROM operations WHERE operation_id=?",
            (operation_id,),
        ).fetchone()
        if operation is None:
            raise AuthorizationRegistrationError("authorization_not_found")
        if operation["status"] != "authorized":
            raise AuthorizationRegistrationError("authorization_not_claimable")
        if operation["request_digest"] != request_digest:
            raise AuthorizationRegistrationError("request_digest_mismatch")
        if operation["expires_at"] <= current:
            raise AuthorizationRegistrationError("authorization_expired")

        lease_expires_at = current + lease_seconds
        if lease_expires_at > operation["expires_at"]:
            raise AuthorizationRegistrationError("lease_exceeds_authorization")

        existing = connection.execute(
            "SELECT 1 FROM execution_claims WHERE operation_id=? OR claim_id=? LIMIT 1",
            (operation_id, claim_id),
        ).fetchone()
        if existing is not None:
            raise AuthorizationRegistrationError("execution_claim_conflict")

        connection.execute(
            "INSERT INTO execution_claims (operation_id,claim_id,request_digest,claimed_at,lease_expires_at) VALUES (?,?,?,?,?)",
            (operation_id, claim_id, request_digest, current, lease_expires_at),
        )
        details = json.dumps(
            {"claim_id": claim_id, "request_digest": request_digest,
             "lease_expires_at": lease_expires_at},
            sort_keys=True, separators=(",", ":"), ensure_ascii=True,
        )
        connection.execute(
            "INSERT INTO audit_events (operation_id,event_type,event_at,actor,details_json) VALUES (?,?,?,?,?)",
            (operation_id, "execution_claimed", current, ACTOR, details),
        )
        connection.execute("COMMIT")
        return {
            "operation_id": operation_id,
            "claim_id": claim_id,
            "request_digest": request_digest,
            "claimed_at": current,
            "lease_expires_at": lease_expires_at,
        }
    except AuthorizationRegistrationError:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise
    except sqlite3.IntegrityError as exc:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise AuthorizationRegistrationError("execution_claim_integrity_error") from exc
    except Exception:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise
    finally:
        connection.close()
PY
python3 -m py_compile /usr/local/libexec/firewall_authorization_db.py
