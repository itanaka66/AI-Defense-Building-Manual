# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 178 — Chapter 2: The State-Changing Function
# Section: 2.1 Adding the Function
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c "$(cat <<'PY'
from pathlib import Path

p = Path("app/services/firewall_lifecycle.py")
s = p.read_text()
if any(x in s for x in ("def create_lifecycle(", "def transition_lifecycle(", "TRANSITIONS =")):
    raise SystemExit("ABORT: implementation already exists")

addition = r'''

import json
import re
from uuid import UUID


STATUSES = frozenset({
    "pending", "active", "expiry_observed", "verifying",
    "completed", "recovery_required", "unknown",
})

TRANSITIONS = {
    "pending": frozenset({"active", "unknown"}),
    "active": frozenset({"expiry_observed", "recovery_required"}),
    "expiry_observed": frozenset({"verifying", "recovery_required"}),
    "verifying": frozenset({"completed", "recovery_required"}),
    "unknown": frozenset({"active", "verifying", "recovery_required"}),
    "recovery_required": frozenset({"verifying"}),
    "completed": frozenset(),
}


class FirewallLifecycleError(Exception):
    pass


def _valid_uuid(value):
    try:
        return isinstance(value, str) and str(UUID(value)) == value
    except (ValueError, TypeError, AttributeError):
        return False


def _validate_common(conn, operation_id, request_digest, actor_principal_id,
                     occurred_at, event_id, event_type, evidence_ref, details):
    if not isinstance(conn, sqlite3.Connection) or not conn.in_transaction:
        raise FirewallLifecycleError("Active caller transaction required")
    if not _valid_uuid(operation_id) or not _valid_uuid(event_id):
        raise FirewallLifecycleError("Invalid operation or event ID")
    if not isinstance(request_digest, str) or re.fullmatch(r"[0-9a-f]{64}", request_digest) is None:
        raise FirewallLifecycleError("Invalid request digest")
    if not isinstance(actor_principal_id, str) or not actor_principal_id.strip():
        raise FirewallLifecycleError("Invalid actor principal")
    if not isinstance(occurred_at, str) or not occurred_at:
        raise FirewallLifecycleError("Invalid event timestamp")
    if not isinstance(event_type, str) or not event_type.strip():
        raise FirewallLifecycleError("Invalid event type")
    if evidence_ref is not None and (not isinstance(evidence_ref, str) or not evidence_ref.strip()):
        raise FirewallLifecycleError("Invalid evidence reference")
    if not isinstance(details, dict):
        raise FirewallLifecycleError("Event details must be an object")
    try:
        return json.dumps(details, sort_keys=True, separators=(",", ":"),
                          ensure_ascii=False, allow_nan=False)
    except (TypeError, ValueError) as exc:
        raise FirewallLifecycleError("Invalid event details") from exc


def create_lifecycle(conn, *, operation_id, request_digest,
                     actor_principal_id, occurred_at, event_id,
                     evidence_ref=None, details=None):
    """Create a pending lifecycle after matching authorization registration."""
    if details is None:
        details = {}
    encoded = _validate_common(
        conn, operation_id, request_digest, actor_principal_id,
        occurred_at, event_id, "created", evidence_ref, details,
    )
    savepoint = "firewall_lifecycle_create"
    conn.execute("SAVEPOINT " + savepoint)
    try:
        outbox = conn.execute(
            "SELECT request_digest, status FROM firewall_authorization_outbox WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()
        if (outbox is None or outbox["request_digest"] != request_digest
                or outbox["status"] != "registered"):
            raise FirewallLifecycleError("Authorization identity or state conflict")
        conn.execute(
            "INSERT INTO firewall_lifecycle "
            "(operation_id, request_digest, status, created_at, updated_at) "
            "VALUES (?, ?, ?, ?, ?)",
            (operation_id, request_digest, "pending", occurred_at, occurred_at),
        )
        conn.execute(
            "INSERT INTO firewall_lifecycle_events "
            "(event_id, operation_id, from_status, to_status, event_type, "
            "actor_principal_id, evidence_ref, details_json, occurred_at) "
            "VALUES (?, ?, NULL, ?, ?, ?, ?, ?, ?)",
            (event_id, operation_id, "pending", "created",
             actor_principal_id, evidence_ref, encoded, occurred_at),
        )
        row = conn.execute(
            "SELECT operation_id, request_digest, status, created_at, updated_at, verified_at "
            "FROM firewall_lifecycle WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()
        conn.execute("RELEASE SAVEPOINT " + savepoint)
        return dict(row)
    except Exception as exc:
        conn.execute("ROLLBACK TO SAVEPOINT " + savepoint)
        conn.execute("RELEASE SAVEPOINT " + savepoint)
        if isinstance(exc, FirewallLifecycleError):
            raise
        raise FirewallLifecycleError("Lifecycle creation failed") from exc


def transition_lifecycle(conn, *, operation_id, request_digest,
                         expected_status, new_status, actor_principal_id,
                         occurred_at, event_id, event_type,
                         evidence_ref=None, details=None):
    """Atomically update lifecycle state and append its event."""
    if details is None:
        details = {}
    encoded = _validate_common(
        conn, operation_id, request_digest, actor_principal_id,
        occurred_at, event_id, event_type, evidence_ref, details,
    )
    if expected_status not in STATUSES or new_status not in STATUSES:
        raise FirewallLifecycleError("Invalid lifecycle status")
    if new_status not in TRANSITIONS[expected_status]:
        raise FirewallLifecycleError("Lifecycle transition is not permitted")
    if new_status in {"active", "expiry_observed", "verifying", "completed"} and evidence_ref is None:
        raise FirewallLifecycleError("Evidence reference required for this transition")

    savepoint = "firewall_lifecycle_transition"
    conn.execute("SAVEPOINT " + savepoint)
    try:
        row = conn.execute(
            "SELECT request_digest, status FROM firewall_lifecycle WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()
        if row is None or row["request_digest"] != request_digest:
            raise FirewallLifecycleError("Lifecycle identity conflict")
        if row["status"] != expected_status:
            raise FirewallLifecycleError("Lifecycle state conflict")

        cursor = conn.execute(
            "UPDATE firewall_lifecycle SET status = ?, updated_at = ?, "
            "verified_at = CASE WHEN ? = ? THEN ? ELSE verified_at END "
            "WHERE operation_id = ? AND request_digest = ? AND status = ?",
            (new_status, occurred_at, new_status, "completed", occurred_at,
             operation_id, request_digest, expected_status),
        )
        if cursor.rowcount != 1:
            raise FirewallLifecycleError("Lifecycle concurrent update conflict")

        conn.execute(
            "INSERT INTO firewall_lifecycle_events "
            "(event_id, operation_id, from_status, to_status, event_type, "
            "actor_principal_id, evidence_ref, details_json, occurred_at) "
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
            (event_id, operation_id, expected_status, new_status, event_type,
             actor_principal_id, evidence_ref, encoded, occurred_at),
        )
        result = conn.execute(
            "SELECT operation_id, request_digest, status, created_at, updated_at, verified_at "
            "FROM firewall_lifecycle WHERE operation_id = ?",
            (operation_id,),
        ).fetchone()
        conn.execute("RELEASE SAVEPOINT " + savepoint)
        return dict(result)
    except Exception as exc:
        conn.execute("ROLLBACK TO SAVEPOINT " + savepoint)
        conn.execute("RELEASE SAVEPOINT " + savepoint)
        if isinstance(exc, FirewallLifecycleError):
            raise
        raise FirewallLifecycleError("Lifecycle transition failed") from exc
'''

p.write_text(s + addition)
print("UPDATED", p, "lines", len(p.read_text().splitlines()))
PY
)"
