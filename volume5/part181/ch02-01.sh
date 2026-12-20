# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 181 — Chapter 2: Adding It to Sending and Lookup
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c '
from pathlib import Path
p = Path("app/services/firewall_authorization_transport.py")
s = p.read_text()
old = """        raise FirewallAuthorizationTransportError(
            "Stored authorization record is invalid"
        )

    request = json.dumps(
"""
new = """        raise FirewallAuthorizationTransportError(
            "Stored authorization record is invalid"
        )

    _verify_token_record(
        token,
        operation_id=operation_id,
        request_digest=request_digest,
    )

    request = json.dumps(
"""
if s.count(old) != 1:
    raise SystemExit(f"send insertion point count={s.count(old)}; no changes made")
s = s.replace(old, new, 1)
old = """    block_expiry = _token_block_expiry(token)
    token_jti = _token_jti(token)
    if token_jti != stored_jti:
        raise FirewallAuthorizationTransportError(
            "Stored authorization JTI does not match token"
        )

    request = json.dumps(
"""
new = """    payload = _verify_token_record(
        token,
        operation_id=operation_id,
        request_digest=request_digest,
        expected_jti=stored_jti,
    )
    block_expiry = payload.get("block_expires_at")
    if type(block_expiry) is not int or block_expiry <= 0:
        raise FirewallAuthorizationTransportError(
            "Stored authorization block expiry is invalid"
        )

    request = json.dumps(
"""
if s.count(old) != 1:
    raise SystemExit(f"lookup insertion point count={s.count(old)}; no changes made")
s = s.replace(old, new, 1)
p.write_text(s)
print("UPDATED: authorize and lookup now verify token payload against outbox identity and digest before SSH")
'
