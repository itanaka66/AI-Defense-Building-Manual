# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 161 — Chapter 1: The Signing Service
# Section: 1.1 Writing the Service
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && cat > app/services/firewall_authorization_signer.py <<'PY'
import base64
import hashlib
import ipaddress
import json
import os
import re
import secrets
import stat
import time
from datetime import datetime, timezone

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

from app.core.config import settings
from app.services.analysis_history import _connection
from app.services.execution_gateway import (
    ExecutionIntegrityError,
    claim_execution_for_authorization_in_transaction,
)
from app.services.firewall_authorization_outbox import enqueue_authorization


ISSUER = "vm230-ai-defense-manager"
AUDIENCE = "lxc401-firewall-executor"
DOMAIN = b"FWAUTH1\n"
MAX_TOKEN_LIFETIME = 60
EXPECTED_UID = 999


class FirewallAuthorizationSigningError(Exception):
    pass


def _canonical_json(value: dict) -> bytes:
    return json.dumps(
        value,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False,
    ).encode("utf-8")


def _load_private_key() -> Ed25519PrivateKey:
    path = settings.firewall_authorization_private_key_file

    try:
        metadata = os.lstat(path)
        if not stat.S_ISREG(metadata.st_mode):
            raise FirewallAuthorizationSigningError(
                "Authorization private key must be a regular file"
            )
        if metadata.st_uid != EXPECTED_UID:
            raise FirewallAuthorizationSigningError(
                "Authorization private key owner is invalid"
            )
        if stat.S_IMODE(metadata.st_mode) != 0o600:
            raise FirewallAuthorizationSigningError(
                "Authorization private key permissions are invalid"
            )

        with open(path, "rb") as key_file:
            key_data = key_file.read(4096)

        key = serialization.load_pem_private_key(
            key_data,
            password=None,
        )
    except FirewallAuthorizationSigningError:
        raise
    except Exception as exc:
        raise FirewallAuthorizationSigningError(
            "Authorization private key could not be loaded"
        ) from exc

    if not isinstance(key, Ed25519PrivateKey):
        raise FirewallAuthorizationSigningError(
            "Authorization private key must use Ed25519"
        )

    return key


def create_authorization_for_approved_proposal(
    *,
    proposal_id: str,
    executor_id: str,
    executor_principal_id: str,
) -> dict:
    """Atomically claim, sign, and persist one authorization token."""
    private_key = _load_private_key()

    now = int(time.time())
    token_expires_at = now + MAX_TOKEN_LIFETIME
    created_at = datetime.now(timezone.utc).isoformat()

    try:
        with _connection() as conn:
            conn.execute("BEGIN IMMEDIATE")

            claimed = claim_execution_for_authorization_in_transaction(
                conn,
                proposal_id,
                executor_id,
                executor_principal_id,
            )

            if claimed["action_type"] != "temporary_block_ip":
                raise FirewallAuthorizationSigningError(
                    "Only temporary_block_ip can receive firewall authorization"
                )

            target_ip = claimed["target_ip"]
            ttl = claimed["ttl_seconds"]

            if not isinstance(target_ip, str):
                raise FirewallAuthorizationSigningError("Invalid target IP")

            address = ipaddress.ip_address(target_ip)
            if (
                address.version != 4
                or str(address) != target_ip
                or not address.is_global
                or address.is_multicast
                or address.is_reserved
                or address.is_loopback
                or address.is_link_local
                or address.is_unspecified
            ):
                raise FirewallAuthorizationSigningError(
                    "Target IP is not permitted"
                )

            if type(ttl) is not int or not 1 <= ttl <= 900:
                raise FirewallAuthorizationSigningError("Invalid TTL")

            operation_id = claimed["execution_id"]
            jti = secrets.token_hex(32)

            payload = {
                "version": 1,
                "issuer": ISSUER,
                "audience": AUDIENCE,
                "operation_id": operation_id,
                "jti": jti,
                "approval_id": claimed["approval_id"],
                "audit_id": claimed["audit_id"],
                "ip": target_ip,
                "ttl": ttl,
                "issued_at": now,
                "token_expires_at": token_expires_at,
                "block_expires_at": now + ttl,
            }

            signed_bytes = DOMAIN + _canonical_json(payload)
            signature = private_key.sign(signed_bytes)

            envelope = {
                "payload": payload,
                "signature": base64.b64encode(signature).decode("ascii"),
            }
            token = json.dumps(
                envelope,
                sort_keys=True,
                separators=(",", ":"),
                ensure_ascii=False,
                allow_nan=False,
            )

            if len(token.encode("utf-8")) > 4096:
                raise FirewallAuthorizationSigningError(
                    "Authorization token exceeds size limit"
                )

            request_digest = hashlib.sha256(
                _canonical_json(payload)
            ).hexdigest()

            outbox_record = enqueue_authorization(
                conn,
                operation_id=operation_id,
                execution_id=claimed["execution_id"],
                jti=jti,
                token=token,
                request_digest=request_digest,
                created_at=created_at,
            )

            return {
                "operation_id": operation_id,
                "execution_id": claimed["execution_id"],
                "status": outbox_record["status"],
                "request_digest": request_digest,
                "token_expires_at": token_expires_at,
            }

    except (ExecutionIntegrityError, FirewallAuthorizationSigningError):
        raise
    except Exception as exc:
        raise FirewallAuthorizationSigningError(
            "Authorization creation failed"
        ) from exc
PY
