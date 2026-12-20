# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 4: Trying Verification with Temporary Keys
# Section: 4.2 Boundary Values
# Run on: LXC401
# Script 3 of chapter 4 in this part

python3 -c '
import sys, os, json, time, uuid, base64, tempfile
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization as fa

now = 2000000000
key = Ed25519PrivateKey.generate()
payload = {
    "version": 1, "issuer": fa.ISSUER, "audience": fa.AUDIENCE,
    "operation_id": str(uuid.uuid4()), "jti": "c" * 64,
    "approval_id": "test-approval", "audit_id": "test-audit",
    "ip": "8.8.8.8", "ttl": 900, "issued_at": now,
    "token_expires_at": now + 30, "block_expires_at": now + 900
}
def token_for(p):
    sig = key.sign(fa.DOMAIN + fa.canonical_json(p))
    return json.dumps({"payload": p, "signature": base64.b64encode(sig).decode()}, separators=(",", ":")).encode()
fd, path = tempfile.mkstemp(prefix="fa-boundary-pub-")
old = fa.PUBLIC_KEY_PATH
try:
    with os.fdopen(fd, "wb") as f:
        f.write(key.public_key().public_bytes_raw())
    fa.PUBLIC_KEY_PATH = path
    valid = token_for(payload)
    try:
        result = fa.verify_token(valid, now=now)
        print("valid_token=ACCEPT")
        print("effective_expiry=" + str(result["effective_expires_at"]))
    except Exception as e:
        print("valid_token=FAIL:" + str(e))

    cases = [
        ("wrong_issuer", {"issuer": "attacker"}),
        ("wrong_audience", {"audience": "other"}),
        ("unsupported_version", {"version": 2}),
        ("invalid_operation_id", {"operation_id": "not-a-uuid"}),
        ("invalid_jti", {"jti": "G" * 64}),
        ("invalid_approval_id", {"approval_id": "bad value"}),
        ("invalid_audit_id", {"audit_id": ""}),
        ("private_ip", {"ip": "192.168.1.1"}),
        ("noncanonical_ip", {"ip": "008.008.008.008"}),
        ("invalid_ttl_low", {"ttl": 0}),
        ("invalid_ttl_high", {"ttl": 901}),
        ("boolean_integer", {"ttl": True}),
        ("invalid_token_time", {"token_expires_at": now}),
        ("token_lifetime_exceeded", {"token_expires_at": now + 61}),
        ("block_expiry_mismatch", {"block_expires_at": now + 899}),
        ("issued_in_future", {"issued_at": now + 31, "token_expires_at": now + 61, "block_expires_at": now + 931}),
        ("token_expired", {"issued_at": now - 100, "token_expires_at": now - 70, "block_expires_at": now + 800}),
    ]
    for name, changes in cases:
        p = dict(payload)
        p.update(changes)
        try:
            fa.verify_token(token_for(p), now=now)
            print(name + "=UNEXPECTED_ACCEPT")
        except fa.AuthorizationError as e:
            print(name + "=REJECT:" + str(e))

    duplicate = b"{\"payload\":{},\"signature\":\"x\",\"signature\":\"x\"}"
    oversized = b" " * (fa.MAX_INPUT + 1)
    malformed = b"{invalid"
    for name, raw in [
        ("duplicate_json_key", duplicate),
        ("oversized_input", oversized),
        ("malformed_json", malformed),
        ("invalid_json_constant", b"{\"x\":NaN}")
    ]:
        try:
            fa.verify_token(raw, now=now)
            print(name + "=UNEXPECTED_ACCEPT")
        except fa.AuthorizationError as e:
            print(name + "=REJECT:" + str(e))
finally:
    fa.PUBLIC_KEY_PATH = old
    os.unlink(path)
'
