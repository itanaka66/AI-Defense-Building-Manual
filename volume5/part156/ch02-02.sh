# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 156 — Chapter 2: Building the Module
# Section: 2.2 Writing the Module
# Run on: LXC401
# Script 2 of chapter 2 in this part

cat > /usr/local/libexec/firewall_authorization.py <<'PY'
#!/usr/bin/python3
import base64
import binascii
import ipaddress
import json
import re
import time
import uuid

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

PUBLIC_KEY_PATH = "/etc/firewall-executor/authorization-ed25519.pub"
ISSUER = "vm230-ai-defense-manager"
AUDIENCE = "lxc401-firewall-executor"
DOMAIN = b"FWAUTH1\n"
MAX_INPUT = 4096
MAX_TOKEN_LIFETIME = 60
CLOCK_SKEW = 30

FIELDS = {
    "version", "issuer", "audience", "operation_id", "jti",
    "approval_id", "audit_id", "ip", "ttl", "issued_at",
    "token_expires_at", "block_expires_at"
}

class AuthorizationError(Exception):
    pass

def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise AuthorizationError("duplicate_json_key")
        result[key] = value
    return result

def canonical_json(payload):
    return json.dumps(
        payload,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
        allow_nan=False
    ).encode("utf-8")

def verify_token(raw, now=None):
    if not isinstance(raw, bytes) or len(raw) > MAX_INPUT:
        raise AuthorizationError("input_too_large_or_invalid")

    try:
        envelope = json.loads(
            raw.decode("utf-8"),
            object_pairs_hook=unique_object,
            parse_constant=lambda value: (_ for _ in ()).throw(
                AuthorizationError("invalid_json_constant")
            )
        )
    except AuthorizationError:
        raise
    except Exception:
        raise AuthorizationError("invalid_json")

    if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
        raise AuthorizationError("invalid_envelope")

    payload = envelope["payload"]
    signature_text = envelope["signature"]

    if not isinstance(payload, dict) or set(payload) != FIELDS:
        raise AuthorizationError("invalid_payload_fields")

    if not isinstance(signature_text, str):
        raise AuthorizationError("invalid_signature_format")

    if any(type(payload[k]) is not int for k in (
        "version", "ttl", "issued_at", "token_expires_at", "block_expires_at"
    )):
        raise AuthorizationError("invalid_integer_field")

    if payload["version"] != 1:
        raise AuthorizationError("unsupported_version")

    if payload["issuer"] != ISSUER or payload["audience"] != AUDIENCE:
        raise AuthorizationError("issuer_or_audience_mismatch")

    try:
        if str(uuid.UUID(payload["operation_id"])) != payload["operation_id"]:
            raise ValueError()
    except Exception:
        raise AuthorizationError("invalid_operation_id")

    if not isinstance(payload["jti"], str) or not re.fullmatch(
        r"[0-9a-f]{64}", payload["jti"]
    ):
        raise AuthorizationError("invalid_jti")

    for field in ("approval_id", "audit_id"):
        value = payload[field]
        if not isinstance(value, str) or not re.fullmatch(
            r"[A-Za-z0-9._:-]{1,128}", value
        ):
            raise AuthorizationError("invalid_" + field)

    if not isinstance(payload["ip"], str):
        raise AuthorizationError("invalid_ip")

    try:
        address = ipaddress.ip_address(payload["ip"])
    except ValueError:
        raise AuthorizationError("invalid_ip")

    if (
        address.version != 4
        or str(address) != payload["ip"]
        or not address.is_global
        or address.is_multicast
        or address.is_reserved
        or address.is_loopback
        or address.is_link_local
        or address.is_unspecified
    ):
        raise AuthorizationError("ip_not_permitted")

    ttl = payload["ttl"]
    if not 1 <= ttl <= 900:
        raise AuthorizationError("invalid_ttl")

    issued = payload["issued_at"]
    token_expiry = payload["token_expires_at"]
    block_expiry = payload["block_expires_at"]

    if issued <= 0 or token_expiry <= issued:
        raise AuthorizationError("invalid_token_time")

    if token_expiry - issued > MAX_TOKEN_LIFETIME:
        raise AuthorizationError("token_lifetime_exceeded")

    if block_expiry != issued + ttl:
        raise AuthorizationError("block_expiry_mismatch")

    current = int(time.time()) if now is None else now
    if type(current) is not int:
        raise AuthorizationError("invalid_verification_time")

    if issued > current + CLOCK_SKEW:
        raise AuthorizationError("issued_in_future")

    if current > token_expiry:
        raise AuthorizationError("token_expired")

    if current >= block_expiry:
        raise AuthorizationError("block_expired")

    try:
        signature = base64.b64decode(
            signature_text.encode("ascii"), validate=True
        )
    except (ValueError, UnicodeEncodeError, binascii.Error):
        raise AuthorizationError("invalid_signature_format")

    if len(signature) != 64:
        raise AuthorizationError("invalid_signature_length")

    try:
        with open(PUBLIC_KEY_PATH, "rb") as key_file:
            key_bytes = key_file.read(33)
        if len(key_bytes) != 32:
            raise AuthorizationError("invalid_public_key")
        public_key = Ed25519PublicKey.from_public_bytes(key_bytes)
        public_key.verify(signature, DOMAIN + canonical_json(payload))
    except InvalidSignature:
        raise AuthorizationError("signature_invalid")
    except AuthorizationError:
        raise
    except Exception:
        raise AuthorizationError("signature_verification_failed")

    return payload
PY
chown root:root /usr/local/libexec/firewall_authorization.py
chmod 644 /usr/local/libexec/firewall_authorization.py
python3 -m py_compile /usr/local/libexec/firewall_authorization.py
