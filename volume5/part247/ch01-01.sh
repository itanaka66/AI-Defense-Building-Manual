# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 247 — Chapter 1: Adding the Evidence Check
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && /usr/bin/python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text(encoding="utf-8")

marker = "\ndef start_execution_from_database(\n"
if source.count(marker) != 1:
    raise SystemExit("PATCH_ABORT: start wrapper marker count is not 1")

helper = '''

def _require_valid_firewall_inspect_evidence(
    conn: sqlite3.Connection,
    execution_id: str,
) -> None:
    """Require fresh, signed, actionable read-only Inspect evidence."""
    from app.services import firewall_inspect_evidence_store as evidence_store

    try:
        rows = conn.execute(
            """
            SELECT
                a.operation_id,
                a.request_digest,
                c.claim_id
            FROM firewall_authorization_outbox AS a
            JOIN firewall_claim_outbox AS c
                ON c.operation_id = a.operation_id
            WHERE a.execution_id = ?
            """,
            (execution_id,),
        ).fetchall()

        if len(rows) != 1:
            raise ExecutionIntegrityError(
                "Exactly one authorization and claim pair is required for Inspect Evidence"
            )

        row = rows[0]
        if (
            row["operation_id"] != execution_id
            or not isinstance(row["request_digest"], str)
            or len(row["request_digest"]) != 64
            or any(
                char not in "0123456789abcdef"
                for char in row["request_digest"]
            )
        ):
            raise ExecutionIntegrityError(
                "Inspect Evidence authorization binding is inconsistent"
            )

        payload = evidence_store.verify_stored_evidence(
            conn,
            operation_id=row["operation_id"],
            request_digest=row["request_digest"],
            claim_id=row["claim_id"],
        )

        snapshot = payload.get("snapshot")
        if (
            not isinstance(snapshot, dict)
            or payload.get("authorization_state") != "active"
            or payload.get("claim_state") != "active"
            or payload.get("firewall_state") != "set_present"
            or payload.get("candidate_drop_rule") is not True
            or payload.get("set_membership") is not False
            or payload.get("remaining_seconds") != 0
            or payload.get("effective_blocked") is not None
            or payload.get("mutated") is not False
            or snapshot.get("installed") is not True
            or snapshot.get("set_present") is not True
            or snapshot.get("rule_present") is not True
            or snapshot.get("membership") is not False
            or snapshot.get("remaining_seconds") != 0
            or snapshot.get("effective_blocked") is not None
            or snapshot.get("mutated") is not False
        ):
            raise ExecutionIntegrityError(
                "Inspect Evidence does not establish an actionable firewall state"
            )

    except ExecutionIntegrityError:
        raise
    except (
        evidence_store.FirewallInspectEvidenceStoreError,
        sqlite3.Error,
        KeyError,
        TypeError,
        ValueError,
    ) as exc:
        raise ExecutionIntegrityError(
            "Valid actionable Firewall Inspect Evidence is required"
        ) from exc

'''

updated = source.replace(marker, helper + marker)

old = '''        _require_valid_firewall_claim(conn, execution_id)
        return start_execution(
'''
new = '''        _require_valid_firewall_claim(conn, execution_id)
        _require_valid_firewall_inspect_evidence(conn, execution_id)
        return start_execution(
'''
if updated.count(old) != 1:
    raise SystemExit("PATCH_ABORT: start gate insertion point count is not 1")
updated = updated.replace(old, new)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-inspect-evidence-gate")
if backup.exists():
    raise SystemExit("PATCH_ABORT: backup already exists: " + str(backup))
shutil.copy2(path, backup)

fd, temp_name = tempfile.mkstemp(
    prefix=".execution_gateway.",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write(updated)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temp_name, path)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("BACKUP_CREATED", backup)
print("AST_PARSE_PASS")
print("EVIDENCE_GATE_INSERTED")
print("LINES", len(updated.splitlines()))
PY
