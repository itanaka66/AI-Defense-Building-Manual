# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 196 — Chapter 1: Building the Sending Process
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && cat > app/services/firewall_claim_transport.py.tmp <<'PY'
import json
import re
import subprocess
import time
from datetime import datetime, timezone
from uuid import UUID

from app.services.analysis_history import _connection
from app.services.firewall_authorization_transport import (
    SSH_TIMEOUT_SECONDS,
    _ssh_arguments,
)
from app.services.firewall_claim_outbox import (
    claim_pending,
    get_pending_claims,
    mark_claimed,
)


MAX_RESPONSE_BYTES = 4096
LEASE_SECONDS = 30


class FirewallClaimTransportError(Exception):
    pass


def _reject_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("Duplicate JSON key")
        result[key] = value
    return result


def _reject_json_constant(value):
    raise ValueError("Invalid JSON constant")


def _validate_record(record):
    if not isinstance(record, dict):
        raise FirewallClaimTransportError("Stored claim record is invalid")

    operation_id = record.get("operation_id")
    request_digest = record.get("request_digest")
    claim_id = record.get("claim_id")

    try:
        if not isinstance(operation_id, str) or str(UUID(operation_id)) != operation_id:
            raise ValueError
        if not isinstance(claim_id, str) or str(UUID(claim_id)) != claim_id:
            raise ValueError
    except (ValueError, TypeError, AttributeError) as exc:
        raise FirewallClaimTransportError("Stored claim identity is invalid") from exc

    if not isinstance(request_digest, str) or re.fullmatch(r"[0-9a-f]{64}", request_digest) is None:
        raise FirewallClaimTransportError("Stored claim digest is invalid")

    return operation_id, request_digest, claim_id


def _verify_claim_response(stdout, record):
    if not isinstance(stdout, bytes) or not 1 <= len(stdout) <= MAX_RESPONSE_BYTES:
        raise FirewallClaimTransportError("Claim response size is invalid")

    try:
        response = json.loads(
            stdout.decode("utf-8"),
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=_reject_json_constant,
        )
    except (UnicodeDecodeError, json.JSONDecodeError, ValueError) as exc:
        raise FirewallClaimTransportError("Claim response is not valid strict JSON") from exc

    expected_keys = {
        "ok",
        "action",
        "operation_id",
        "claim_id",
        "request_digest",
        "claimed_at",
        "lease_expires_at",
        "claim_persisted",
        "firewall_mutated",
    }
    operation_id, request_digest, claim_id = _validate_record(record)

    if not isinstance(response, dict) or set(response) != expected_keys:
        raise FirewallClaimTransportError("Claim response fields are invalid")

    claimed_at = response["claimed_at"]
    lease_expires_at = response["lease_expires_at"]

    if (
        response["ok"] is not True
        or response["action"] != "claim"
        or response["operation_id"] != operation_id
        or response["claim_id"] != claim_id
        or response["request_digest"] != request_digest
        or type(claimed_at) is not int
        or type(lease_expires_at) is not int
        or claimed_at <= 0
        or lease_expires_at - claimed_at != LEASE_SECONDS
        or response["claim_persisted"] is not True
        or response["firewall_mutated"] is not False
    ):
        raise FirewallClaimTransportError("Claim response verification failed")

    return json.dumps(
        response,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False,
    )


def _send_claim_record(record):
    operation_id, request_digest, claim_id = _validate_record(record)

    request = json.dumps(
        {
            "action": "claim",
            "operation_id": operation_id,
            "request_digest": request_digest,
            "claim_id": claim_id,
        },
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False,
    ).encode("utf-8")

    try:
        completed = subprocess.run(
            _ssh_arguments(),
            input=request,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=SSH_TIMEOUT_SECONDS,
            check=False,
            close_fds=True,
            shell=False,
        )
    except subprocess.TimeoutExpired as exc:
        raise FirewallClaimTransportError(
            "Claim SSH request timed out; outcome is unknown and automatic retry is prohibited"
        ) from exc
    except OSError as exc:
        raise FirewallClaimTransportError(
            "Claim SSH transport could not start"
        ) from exc

    if completed.returncode != 0:
        raise FirewallClaimTransportError(
            "Claim SSH request failed; outcome is unknown and automatic retry is prohibited"
        )

    return _verify_claim_response(completed.stdout, record)


def send_pending_claims(*, limit=10):
    if type(limit) is not int or not 1 <= limit <= 100:
        raise FirewallClaimTransportError("Invalid claim limit")

    with _connection() as conn:
        records = get_pending_claims(conn, limit=limit)

    result = {
        "selected": len(records),
        "attempted": 0,
        "confirmed": 0,
        "recovery_required": 0,
        "unknown": 0,
        "rejected": 0,
    }

    for record in records:
        try:
            operation_id, request_digest, claim_id = _validate_record(record)
        except FirewallClaimTransportError:
            result["rejected"] += 1
            continue

        attempted_at = datetime.now(timezone.utc).isoformat(timespec="seconds")

        try:
            with _connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                claim_pending(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    attempted_at=attempted_at,
                )
                conn.commit()
        except Exception:
            result["rejected"] += 1
            continue

        result["attempted"] += 1

        try:
            response_json = _send_claim_record(record)
            response = json.loads(response_json)
        except Exception:
            result["unknown"] += 1
            continue

        try:
            with _connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                confirmed = mark_claimed(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    claim_id=claim_id,
                    claimed_at=response["claimed_at"],
                    lease_expires_at=response["lease_expires_at"],
                    response_json=response_json,
                    now=int(time.time()),
                )
                conn.commit()
        except Exception:
            result["unknown"] += 1
            continue

        if confirmed:
            result["confirmed"] += 1
        else:
            result["recovery_required"] += 1

    return result
PY
python3 -c 'import ast, os; from pathlib import Path; p=Path("app/services/firewall_claim_transport.py.tmp"); target=Path("app/services/firewall_claim_transport.py"); src=p.read_text(); ast.parse(src, filename=str(target)); compile(src, str(target), "exec"); assert not target.exists(), "ABORT: target already exists"; os.replace(p, target); print("SOURCE_CREATED", target, "bytes=" + str(target.stat().st_size))' && sha256sum app/services/firewall_claim_transport.py
