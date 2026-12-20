# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 164 — Chapter 2: The Sending Process
# Section: 2.2 Writing the Sending Module
# Run on: VM 230
# Script 2 of chapter 2 in this part

cat > /opt/ai-defense-manager/app/services/firewall_authorization_transport.py <<'PY'
import json
import subprocess
from datetime import datetime, timezone

from app.services.analysis_history import _connection
from app.services.firewall_authorization_outbox import (
    AuthorizationOutboxError,
    get_pending_authorizations,
    mark_authorization_registered,
)


SSH_BINARY = "/usr/bin/ssh"
SSH_PRIVATE_KEY = (
    "/etc/ai-defense-manager/credentials/firewall-executor_ed25519"
)
SSH_KNOWN_HOSTS = (
    "/etc/ai-defense-manager/credentials/firewall-executor_known_hosts"
)
SSH_DESTINATION = "firewall-executor@192.168.0.250"
SSH_TIMEOUT_SECONDS = 15
MAX_RESPONSE_BYTES = 4096


class FirewallAuthorizationTransportError(Exception):
    pass


def _reject_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("Duplicate JSON key")
        result[key] = value
    return result


def _ssh_arguments() -> list[str]:
    return [
        SSH_BINARY,
        "-T",
        "-i", SSH_PRIVATE_KEY,
        "-o", "BatchMode=yes",
        "-o", "IdentitiesOnly=yes",
        "-o", "StrictHostKeyChecking=yes",
        "-o", f"UserKnownHostsFile={SSH_KNOWN_HOSTS}",
        "-o", "ConnectTimeout=5",
        "-o", "ClearAllForwardings=yes",
        SSH_DESTINATION,
    ]


def _verify_response(
    stdout: bytes,
    *,
    operation_id: str,
    request_digest: str,
) -> str:
    if not isinstance(stdout, bytes) or not 1 <= len(stdout) <= MAX_RESPONSE_BYTES:
        raise FirewallAuthorizationTransportError(
            "Authorization response size is invalid"
        )

    try:
        response = json.loads(
            stdout.decode("utf-8"),
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=lambda value: (_ for _ in ()).throw(
                ValueError("Invalid JSON constant")
            ),
        )
    except (UnicodeDecodeError, json.JSONDecodeError, ValueError) as exc:
        raise FirewallAuthorizationTransportError(
            "Authorization response is not valid strict JSON"
        ) from exc

    expected_keys = {
        "ok",
        "action",
        "operation_id",
        "status",
        "expires_at",
        "request_digest",
        "mutated",
    }
    if not isinstance(response, dict) or set(response) != expected_keys:
        raise FirewallAuthorizationTransportError(
            "Authorization response fields are invalid"
        )

    if (
        response["ok"] is not True
        or response["action"] != "authorize"
        or response["operation_id"] != operation_id
        or response["status"] != "authorized"
        or type(response["expires_at"]) is not int
        or response["expires_at"] <= 0
        or response["request_digest"] != request_digest
        or response["mutated"] is not False
    ):
        raise FirewallAuthorizationTransportError(
            "Authorization response verification failed"
        )

    return json.dumps(
        response,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False,
    )


def _send_record(record: dict) -> str:
    token = record.get("token")
    operation_id = record.get("operation_id")
    request_digest = record.get("request_digest")

    if (
        not isinstance(token, str)
        or not token
        or len(token.encode("utf-8")) > 4096
        or not isinstance(operation_id, str)
        or not isinstance(request_digest, str)
    ):
        raise FirewallAuthorizationTransportError(
            "Stored authorization record is invalid"
        )

    request = json.dumps(
        {"action": "authorize", "token": token},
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
        raise FirewallAuthorizationTransportError(
            "Authorization SSH request timed out; retry the exact stored token"
        ) from exc
    except OSError as exc:
        raise FirewallAuthorizationTransportError(
            "Authorization SSH transport could not start"
        ) from exc

    if completed.returncode != 0:
        raise FirewallAuthorizationTransportError(
            "Authorization SSH request failed; retry the exact stored token"
        )

    return _verify_response(
        completed.stdout,
        operation_id=operation_id,
        request_digest=request_digest,
    )


def send_pending_authorizations(*, limit: int = 10) -> dict:
    """Send stored pending tokens; never starts execution or changes nftables."""
    with _connection() as conn:
        records = get_pending_authorizations(conn, limit=limit)

    sent = 0
    failed = 0

    for record in records:
        try:
            response_json = _send_record(record)
            registered_at = datetime.now(timezone.utc).isoformat()

            with _connection() as conn:
                conn.execute("BEGIN IMMEDIATE")
                mark_authorization_registered(
                    conn,
                    operation_id=record["operation_id"],
                    request_digest=record["request_digest"],
                    response_json=response_json,
                    registered_at=registered_at,
                )
                conn.commit()

            sent += 1
        except (
            FirewallAuthorizationTransportError,
            AuthorizationOutboxError,
            OSError,
        ):
            failed += 1

    return {
        "selected": len(records),
        "registered": sent,
        "failed": failed,
    }
PY
