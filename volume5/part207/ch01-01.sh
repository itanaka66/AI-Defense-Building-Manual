# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 207 — Chapter 1: Adding the Gate
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import os
import shutil
import tempfile
from pathlib import Path

path = Path("app/services/execution_gateway.py")
backup = Path("app/services/execution_gateway.py.pre-firewall-claim-gate")
source = path.read_text()

assert not backup.exists(), "Backup already exists; refusing to overwrite"
assert source.count("def start_execution_from_database(") == 1

old = '''def start_execution_from_database(
    execution_id: str,
    executor_id: str,
    executor_principal_id: str | None = None,
) -> dict:
    """Start a claimed execution using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return start_execution(
            conn,
            execution_id,
            executor_id,
            executor_principal_id=executor_principal_id,
        )
'''

new = '''def _require_valid_firewall_claim(
    conn: sqlite3.Connection,
    execution_id: str,
) -> None:
    """Fail closed unless the remote authorization and claim lease are valid."""
    try:
        execution = conn.execute(
            "SELECT action_type FROM execution_records WHERE execution_id = ?",
            (execution_id,),
        ).fetchone()
        if execution is None or execution["action_type"] != "temporary_block_ip":
            return

        rows = conn.execute(
            """
            SELECT
                a.operation_id, a.execution_id, a.request_digest,
                a.status AS authorization_status,
                c.operation_id AS claim_operation_id,
                c.request_digest AS claim_digest,
                c.claim_id, c.status AS claim_status,
                c.claimed_at, c.lease_expires_at
            FROM firewall_authorization_outbox AS a
            LEFT JOIN firewall_claim_outbox AS c
                ON c.operation_id = a.operation_id
            WHERE a.execution_id = ?
            """,
            (execution_id,),
        ).fetchall()
    except sqlite3.Error as exc:
        raise ExecutionIntegrityError(
            "Firewall authorization or claim outbox is unavailable"
        ) from exc

    if len(rows) != 1:
        raise ExecutionIntegrityError(
            "Exactly one firewall authorization record is required"
        )

    row = rows[0]
    digest = row["request_digest"]
    if (
        row["operation_id"] != execution_id
        or row["execution_id"] != execution_id
        or row["authorization_status"] != "registered"
        or not isinstance(digest, str)
        or len(digest) != 64
        or any(char not in "0123456789abcdef" for char in digest)
    ):
        raise ExecutionIntegrityError(
            "Firewall authorization record is missing or inconsistent"
        )

    claim_id = row["claim_id"]
    try:
        canonical_claim_id = str(UUID(claim_id))
    except (ValueError, TypeError, AttributeError):
        canonical_claim_id = None

    claimed_at = row["claimed_at"]
    lease_expires_at = row["lease_expires_at"]
    if (
        row["claim_operation_id"] != execution_id
        or row["claim_digest"] != digest
        or row["claim_status"] != "claimed"
        or canonical_claim_id != claim_id
        or type(claimed_at) is not int
        or type(lease_expires_at) is not int
        or claimed_at <= 0
        or lease_expires_at - claimed_at != 30
    ):
        raise ExecutionIntegrityError(
            "Firewall remote claim is missing or inconsistent"
        )

    now = int(datetime.now(timezone.utc).timestamp())
    if not claimed_at <= now < lease_expires_at:
        raise ExecutionIntegrityError(
            "Firewall remote claim lease is not currently valid"
        )


def start_execution_from_database(
    execution_id: str,
    executor_id: str,
    executor_principal_id: str | None = None,
) -> dict:
    """Start execution after validating the remote firewall claim when required."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        conn.execute("BEGIN IMMEDIATE")
        _require_valid_firewall_claim(conn, execution_id)
        return start_execution(
            conn,
            execution_id,
            executor_id,
            executor_principal_id=executor_principal_id,
        )
'''

assert source.count(old) == 1, "Expected wrapper source does not match exactly"
updated = source.replace(old, new, 1)
ast.parse(updated)

shutil.copy2(path, backup)
fd, temp_name = tempfile.mkstemp(
    prefix=path.name + ".",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w") as handle:
        handle.write(updated)
        handle.flush()
        os.fsync(handle.fileno())
    os.replace(temp_name, path)
except Exception:
    if os.path.exists(temp_name):
        os.unlink(temp_name)
    raise

print("SOURCE_UPDATED")
print("AST_VALID")
print("BACKUP_CREATED:", backup)
PY
