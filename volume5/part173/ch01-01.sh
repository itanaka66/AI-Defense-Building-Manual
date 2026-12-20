# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 173 — Chapter 1: Fixing the Sending Process
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
import shutil

p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()
original = s

anchor = """    return expiry



def _token_jti"""
insert = """    return expiry


def _token_block_expiry(token: str) -> int:
    if not isinstance(token, str) or not token or len(token.encode("utf-8")) > 4096:
        raise FirewallAuthorizationTransportError("Stored authorization token is invalid")
    try:
        envelope = json.loads(
            token,
            object_pairs_hook=_reject_duplicate_keys,
            parse_constant=lambda value: (_ for _ in ()).throw(ValueError("Invalid JSON constant")),
        )
    except (json.JSONDecodeError, ValueError) as exc:
        raise FirewallAuthorizationTransportError("Stored authorization token is not valid strict JSON") from exc
    if not isinstance(envelope, dict) or set(envelope) != {"payload", "signature"}:
        raise FirewallAuthorizationTransportError("Stored authorization token envelope is invalid")
    payload = envelope["payload"]
    if not isinstance(payload, dict):
        raise FirewallAuthorizationTransportError("Stored authorization token payload is invalid")
    expiry = payload.get("block_expires_at")
    if type(expiry) is not int or expiry <= 0:
        raise FirewallAuthorizationTransportError("Stored authorization block expiry is invalid")
    return expiry


def _token_jti"""
if s.count(anchor) != 1:
    raise SystemExit("ABORT: token helper insertion anchor count mismatch")
s = s.replace(anchor, insert)

s2 = s.replace(
"""    request_digest: str,
) -> str:
    if not isinstance(stdout, bytes)""",
"""    request_digest: str,
    expected_block_expires_at: int,
) -> str:
    if not isinstance(stdout, bytes)""", 1)
if s2 == s:
    raise SystemExit("ABORT: authorize verifier signature not found")
s = s2

s2 = s.replace(
"""        or response["expires_at"] <= 0
        or response["request_digest"] != request_digest""",
"""        or response["expires_at"] <= 0
        or response["expires_at"] != expected_block_expires_at
        or response["request_digest"] != request_digest""", 1)
if s2 == s:
    raise SystemExit("ABORT: authorize expiry check anchor not found")
s = s2

s2 = s.replace(
"""    authorization_jti: str,
) -> str:
    if not isinstance(stdout, bytes)""",
"""    authorization_jti: str,
    expected_block_expires_at: int,
) -> str:
    if not isinstance(stdout, bytes)""", 1)
if s2 == s:
    raise SystemExit("ABORT: lookup verifier signature not found")
s = s2

s2 = s.replace(
"""        or response["expires_at"] <= 0
        or response["request_digest"] != request_digest""",
"""        or response["expires_at"] <= 0
        or response["expires_at"] != expected_block_expires_at
        or response["request_digest"] != request_digest""", 1)
if s2 == s:
    raise SystemExit("ABORT: lookup expiry check anchor not found")
s = s2

s2 = s.replace(
"""    if int(time.time()) >= _token_expiry(token):
        raise FirewallAuthorizationTokenExpired("Authorization token expired before SSH send")
""",
"""    block_expiry = _token_block_expiry(token)
    if int(time.time()) >= _token_expiry(token):
        raise FirewallAuthorizationTokenExpired("Authorization token expired before SSH send")
""", 1)
if s2 == s:
    raise SystemExit("ABORT: send token validation anchor not found")
s = s2

s2 = s.replace(
"""        request_digest=request_digest,
    )



def _lookup_record""",
"""        request_digest=request_digest,
        expected_block_expires_at=block_expiry,
    )



def _lookup_record""", 1)
if s2 == s:
    raise SystemExit("ABORT: authorize verifier call anchor not found")
s = s2

s2 = s.replace(
"""    token_jti = _token_jti(token)
    if token_jti != stored_jti:""",
"""    block_expiry = _token_block_expiry(token)
    token_jti = _token_jti(token)
    if token_jti != stored_jti:""", 1)
if s2 == s:
    raise SystemExit("ABORT: lookup token validation anchor not found")
s = s2

s2 = s.replace(
"""        request_digest=request_digest,
        authorization_jti=stored_jti,
    )

def send_pending_authorizations""",
"""        request_digest=request_digest,
        authorization_jti=stored_jti,
        expected_block_expires_at=block_expiry,
    )

def send_pending_authorizations""", 1)
if s2 == s:
    raise SystemExit("ABORT: lookup verifier call anchor not found")
s = s2

s2 = s.replace(
"""            response_json = _lookup_record(record)
            response = json.loads(response_json)

            # Never register a remote authorization whose expiry has passed.
            if response["expires_at"] <= int(time.time()):""",
"""            expected_block_expiry = _token_block_expiry(record["token"])
            response_json = _lookup_record(record)
            response = json.loads(response_json)

            # Require the remote record to retain the exact signed block expiry.
            if response["expires_at"] != expected_block_expiry:
                raise FirewallAuthorizationTransportError(
                    "Remote authorization expiry does not match signed token"
                )

            # Never register a remote authorization whose expiry has passed.
            if response["expires_at"] <= int(time.time()):""", 1)
if s2 == s:
    raise SystemExit("ABORT: reconciliation expiry anchor not found")
s = s2

if s == original:
    raise SystemExit("ABORT: no changes generated")
backup = p.with_name(p.name + ".pre-block-expiry-binding")
if not backup.exists():
    shutil.copy2(p, backup)
p.write_text(s)
print("IMPLEMENTATION_PATCH_APPLIED")
print("BACKUP", backup)
'
