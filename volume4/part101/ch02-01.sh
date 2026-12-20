# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 101 — Chapter 2: The Verification Service
# Section: 2.1 Building It
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: /var/tmp/ai-defense-manager-shadow only
# Purpose: add an independent verification service
# Changes: shadow Python source only. Production is not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

cat > app/services/execution_verification_service.py <<'PY'
import hashlib
import re
import sqlite3
from datetime import datetime, timezone
from uuid import UUID, uuid4

from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
)


_ALLOWED_RESULTS = {"verified", "failed", "inconclusive"}
_ALLOWED_EVIDENCE_TYPES = {
    "external_api",
    "firewall_state",
    "system_log",
    "mock_evidence",
    "manual",
}


def _validate_identifier(value: str, field: str) -> str:
    if not isinstance(value, str) or not value.strip():
        raise ExecutionIntegrityError(f"{field} is required")
    value = value.strip()
    if len(value) > 128:
        raise ExecutionIntegrityError(f"{field} is too long")
    return value


def _validate_sha256(value: str | None) -> str | None:
    if value is None:
        return None
    if not isinstance(value, str) or not re.fullmatch(r"[0-9a-fA-F]{64}", value):
        raise ExecutionIntegrityError("evidence_sha256 must be a SHA-256 hex digest")
    return value.lower()


def record_execution_verification(
    conn: sqlite3.Connection,
    execution_id: str,
    verifier_id: str,
    result: str,
    evidence_type: str,
    reason: str,
    evidence_ref: str | None = None,
    evidence_sha256: str | None = None,
) -> dict:
    """Append an independent verification record; performs no external action."""
    try:
        execution_id = str(UUID(execution_id))
    except (ValueError, TypeError, AttributeError) as exc:
        raise ExecutionIntegrityError("Invalid execution_id") from exc

    verifier_id = _validate_identifier(verifier_id, "verifier_id")

    if result not in _ALLOWED_RESULTS:
        raise ExecutionIntegrityError("Unsupported verification result")
    if evidence_type not in _ALLOWED_EVIDENCE_TYPES:
        raise ExecutionIntegrityError("Unsupported evidence_type")
    if not isinstance(reason, str) or not reason.strip() or len(reason) > 1000:
        raise ExecutionIntegrityError("reason must contain 1..1000 characters")

    if evidence_ref is not None:
        if not isinstance(evidence_ref, str) or not evidence_ref.strip():
            raise ExecutionIntegrityError("evidence_ref must be non-empty")
        evidence_ref = evidence_ref.strip()
        if len(evidence_ref) > 2048:
            raise ExecutionIntegrityError("evidence_ref is too long")

    evidence_sha256 = _validate_sha256(evidence_sha256)
    if evidence_ref is None and evidence_sha256 is None:
        raise ExecutionIntegrityError("Evidence reference or SHA-256 is required")

    try:
        conn.execute("BEGIN IMMEDIATE")

        row = conn.execute(
            """
            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError("Execution record not found")

        if verifier_id == row["executor_id"]:
            raise ExecutionIntegrityError(
                "Executor cannot verify their own execution"
            )

        if row["status"] not in {
            "succeeded", "failed", "recovery_required",
            "cancelled", "timed_out",
        }:
            raise ExecutionConflictError(
                "Execution must reach a terminal or recovery state before verification"
            )

        verification_id = str(uuid4())
        verified_at = datetime.now(timezone.utc).isoformat()

        conn.execute(
            """
            INSERT INTO execution_verifications (
                verification_id, execution_id, verifier_id, result,
                evidence_type, evidence_ref, evidence_sha256,
                reason, verified_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                verification_id,
                execution_id,
                verifier_id,
                result,
                evidence_type,
                evidence_ref,
                evidence_sha256,
                reason.strip(),
                verified_at,
            ),
        )

        conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, ?, 'execution_verification', ?, ?)
            """,
            (
                verified_at,
                verifier_id,
                f"execution_verification_{result}",
                verification_id,
                reason.strip(),
            ),
        )

        return {
            "verification_id": verification_id,
            "execution_id": execution_id,
            "verifier_id": verifier_id,
            "result": result,
            "evidence_type": evidence_type,
            "verified_at": verified_at,
        }

    except (
        ExecutionIntegrityError,
        ExecutionConflictError,
        ValueError,
    ):
        conn.rollback()
        raise
    except sqlite3.IntegrityError as exc:
        conn.rollback()
        raise ExecutionConflictError(
            "Verification record conflicts with database constraints"
        ) from exc
    except Exception:
        conn.rollback()
        raise
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_verification_service.py

echo
echo "===== SERVICE SIGNATURE ====="
grep -n -A15 '^def record_execution_verification' \
  app/services/execution_verification_service.py
