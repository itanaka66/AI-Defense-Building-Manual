# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 180 — Chapter 2: Checking the Match at Registration
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_outbox.py"); s=p.read_text(); s=s.replace("import re\nimport sqlite3\n", "import hashlib\nimport json\nimport re\nimport sqlite3\n"); marker="\n\nclass AuthorizationOutboxError(Exception):"; helper="""


def _reject_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("Duplicate JSON key")
        result[key] = value
    return result


def _reject_json_constant(value):
    raise ValueError("Invalid JSON constant")


def _validate_token_consistency(token, operation_id, jti, request_digest):
    try:
        envelope = json.loads(
            token,
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=_reject_json_constant,
        )
        if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
            raise ValueError("Invalid token envelope")
        payload = envelope["payload"]
        if not isinstance(payload, dict):
            raise ValueError("Invalid token payload")
        if envelope["signature"] is not None and not isinstance(envelope["signature"], str):
            raise ValueError("Invalid token signature field")
        if payload.get("operation_id") != operation_id or payload.get("jti") != jti:
            raise ValueError("Token identity mismatch")
        canonical = json.dumps(
            payload,
            sort_keys=True,
            separators=(",", ":"),
            ensure_ascii=False,
            allow_nan=False,
        ).encode("utf-8")
        if hashlib.sha256(canonical).hexdigest() != request_digest:
            raise ValueError("Token request digest mismatch")
    except (ValueError, TypeError, UnicodeError, RecursionError) as exc:
        raise AuthorizationOutboxError("Invalid or inconsistent authorization token") from exc
"""; assert marker in s and "def _validate_token_consistency(" not in s; s=s.replace(marker, helper+marker); target="""    if not isinstance(created_at, str) or not created_at:
        raise AuthorizationOutboxError("Invalid creation timestamp")

    try:
"""; replacement="""    if not isinstance(created_at, str) or not created_at:
        raise AuthorizationOutboxError("Invalid creation timestamp")

    _validate_token_consistency(token, operation_id, jti, request_digest)

    try:
"""; assert target in s; p.write_text(s.replace(target,replacement))'
