# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 181 — Chapter 1: The Checking Function
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()
if "import hashlib\n" not in s:
    s = s.replace("import json\n", "import json\nimport hashlib\n", 1)
needle = """    return jti

def _verify_response(
"""
replacement = """    return jti


def _verify_token_record(
    token: str,
    *,
    operation_id: str,
    request_digest: str,
    expected_jti: str | None = None,
) -> dict:
    try:
        if (
            not isinstance(token, str)
            or not token
            or len(token.encode("utf-8")) > 4096
            or not isinstance(operation_id, str)
            or not isinstance(request_digest, str)
            or re.fullmatch(r"[0-9a-f]{64}", request_digest) is None
        ):
            raise ValueError("Invalid stored authorization identity")

        envelope = json.loads(
            token,
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=lambda value: (_ for _ in ()).throw(
                ValueError("Invalid JSON constant")
            ),
        )
        if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
            raise ValueError("Invalid token envelope")
        payload = envelope["payload"]
        if not isinstance(payload, dict):
            raise ValueError("Invalid token payload")
        if payload.get("operation_id") != operation_id:
            raise ValueError("Token operation ID mismatch")
        jti = payload.get("jti")
        if not isinstance(jti, str) or re.fullmatch(r"[0-9a-f]{64}", jti) is None:
            raise ValueError("Invalid token JTI")
        if expected_jti is not None and jti != expected_jti:
            raise ValueError("Token JTI mismatch")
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
        raise FirewallAuthorizationTransportError(
            "Stored authorization token is inconsistent with its outbox record"
        ) from exc

    return payload


def _verify_response(
"""
if needle not in s:
    raise SystemExit("insertion point not found; no changes made")
p.write_text(s.replace(needle, replacement, 1))
print("ADDED: token-to-outbox identity and digest verifier")
'
