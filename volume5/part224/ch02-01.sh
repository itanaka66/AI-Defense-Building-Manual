# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 2: The Evidence Verification Module
# Run on: VM 230
# Script 1 of chapter 2 in this part

cat > /opt/ai-defense-manager/app/services/firewall_inspect_evidence.py <<'PY'
import base64
import binascii
import json
import os
import re
import stat
import time

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

from app.core.config import settings


DOMAIN = b"FW-INSPECT-EVIDENCE-V1\n"
PROTOCOL = "fw-inspect-evidence-v1"
EXPECTED_KEY_ID = "lxc401-inspect-ed25519-v1"
EXPECTED_UID = 0
MAX_ENVELOPE_BYTES = 16384
MAX_EVIDENCE_AGE_SECONDS = 30
MAX_FUTURE_SKEW_SECONDS = 5


class FirewallInspectEvidenceError(Exception):
    pass


def _canonical_json(value):
    try:
        return json.dumps(
            value,
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
            allow_nan=False,
        ).encode("utf-8")
    except (TypeError, ValueError, UnicodeError) as exc:
        raise FirewallInspectEvidenceError("invalid_signed_payload") from exc


def _load_public_key():
    path = settings.firewall_evidence_public_key_file
    fd = None

    try:
        flags = os.O_RDONLY | getattr(os, "O_CLOEXEC", 0)
        flags |= getattr(os, "O_NOFOLLOW", 0)
        fd = os.open(path, flags)
        metadata = os.fstat(fd)

        if not stat.S_ISREG(metadata.st_mode):
            raise FirewallInspectEvidenceError("public_key_not_regular_file")
        if metadata.st_uid != EXPECTED_UID:
            raise FirewallInspectEvidenceError("public_key_owner_invalid")
        if stat.S_IMODE(metadata.st_mode) != 0o644:
            raise FirewallInspectEvidenceError("public_key_permissions_invalid")
        if not 1 <= metadata.st_size <= 4096:
            raise FirewallInspectEvidenceError("public_key_size_invalid")

        with os.fdopen(fd, "rb") as key_file:
            fd = None
            key_data = key_file.read(4097)

        if len(key_data) != metadata.st_size or len(key_data) > 4096:
            raise FirewallInspectEvidenceError("public_key_size_changed")

        key = serialization.load_pem_public_key(key_data)
    except FirewallInspectEvidenceError:
        raise
    except Exception as exc:
        raise FirewallInspectEvidenceError("public_key_load_failed") from exc
    finally:
        if fd is not None:
            os.close(fd)

    if not isinstance(key, Ed25519PublicKey):
        raise FirewallInspectEvidenceError("public_key_must_be_ed25519")

    return key


def verify_inspect_envelope(
    envelope,
    *,
    operation_id,
    request_digest,
    claim_id,
    nonce,
    now=None,
):
    if not isinstance(envelope, dict) or set(envelope) != {
        "protocol", "key_id", "payload", "signature"
    }:
        raise FirewallInspectEvidenceError("invalid_envelope")

    if envelope["protocol"] != PROTOCOL:
        raise FirewallInspectEvidenceError("invalid_protocol")
    if envelope["key_id"] != EXPECTED_KEY_ID:
        raise FirewallInspectEvidenceError("unexpected_key_id")

    if (
        not isinstance(operation_id, str)
        or not isinstance(request_digest, str)
        or re.fullmatch(r"[0-9a-f]{64}", request_digest) is None
        or not isinstance(claim_id, str)
        or not isinstance(nonce, str)
        or re.fullmatch(r"[0-9a-f]{64}", nonce) is None
    ):
        raise FirewallInspectEvidenceError("invalid_expected_binding")

    payload = envelope["payload"]
    if not isinstance(payload, dict):
        raise FirewallInspectEvidenceError("invalid_payload")

    expected = {
        "operation_id": operation_id,
        "request_digest": request_digest,
        "claim_id": claim_id,
        "nonce": nonce,
    }
    for field, value in expected.items():
        if payload.get(field) != value:
            raise FirewallInspectEvidenceError("request_binding_mismatch")

    authorization = payload.get("authorization")
    if not isinstance(authorization, dict):
        raise FirewallInspectEvidenceError("invalid_authorization_evidence")
    if (
        authorization.get("operation_id") != operation_id
        or authorization.get("request_digest") != request_digest
    ):
        raise FirewallInspectEvidenceError("authorization_binding_mismatch")

    claim = authorization.get("claim")
    if not isinstance(claim, dict) or claim.get("claim_id") != claim_id:
        raise FirewallInspectEvidenceError("authorization_claim_mismatch")

    issued_at = payload.get("issued_at")
    if type(issued_at) is not int:
        raise FirewallInspectEvidenceError("invalid_evidence_timestamp")

    current = int(time.time()) if now is None else now
    if type(current) is not int:
        raise FirewallInspectEvidenceError("invalid_verification_time")
    if issued_at > current + MAX_FUTURE_SKEW_SECONDS:
        raise FirewallInspectEvidenceError("evidence_from_future")
    if current - issued_at > MAX_EVIDENCE_AGE_SECONDS:
        raise FirewallInspectEvidenceError("evidence_expired")

    if payload.get("mutated") is not False:
        raise FirewallInspectEvidenceError("evidence_reports_mutation")
    if payload.get("effective_blocked") is not None:
        raise FirewallInspectEvidenceError("unsupported_effective_block_state")

    signature_text = envelope["signature"]
    if not isinstance(signature_text, str):
        raise FirewallInspectEvidenceError("invalid_signature_encoding")
    try:
        signature = base64.b64decode(signature_text, validate=True)
    except (ValueError, binascii.Error) as exc:
        raise FirewallInspectEvidenceError("invalid_signature_encoding") from exc
    if len(signature) != 64:
        raise FirewallInspectEvidenceError("invalid_signature_length")

    public_key = _load_public_key()
    try:
        public_key.verify(signature, DOMAIN + _canonical_json(payload))
    except InvalidSignature as exc:
        raise FirewallInspectEvidenceError("signature_verification_failed") from exc

    return payload


def verify_inspect_json(
    raw,
    *,
    operation_id,
    request_digest,
    claim_id,
    nonce,
    now=None,
):
    if not isinstance(raw, bytes) or not 1 <= len(raw) <= MAX_ENVELOPE_BYTES:
        raise FirewallInspectEvidenceError("invalid_response_size")

    def reject_duplicates(pairs):
        result = {}
        for key, value in pairs:
            if key in result:
                raise FirewallInspectEvidenceError("duplicate_json_key")
            result[key] = value
        return result

    def reject_constant(_value):
        raise FirewallInspectEvidenceError("invalid_json_constant")

    try:
        response = json.loads(
            raw.decode("utf-8"),
            object_pairs_hook=reject_duplicates,
            parse_constant=reject_constant,
        )
    except FirewallInspectEvidenceError:
        raise
    except (UnicodeError, json.JSONDecodeError, ValueError) as exc:
        raise FirewallInspectEvidenceError("invalid_response_json") from exc

    if not isinstance(response, dict) or set(response) != {
        "ok", "action", "evidence", "mutated"
    }:
        raise FirewallInspectEvidenceError("invalid_inspect_response")
    if response["ok"] is not True or response["action"] != "inspect":
        raise FirewallInspectEvidenceError("inspect_not_successful")
    if response["mutated"] is not False:
        raise FirewallInspectEvidenceError("inspect_reports_mutation")

    return verify_inspect_envelope(
        response["evidence"],
        operation_id=operation_id,
        request_digest=request_digest,
        claim_id=claim_id,
        nonce=nonce,
        now=now,
    )
PY
