# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 4: Trying Verification with Temporary Keys
# Section: 4.1 Valid Signatures and Tampering
# Run on: LXC401
# Script 2 of chapter 4 in this part

python3 -c '
import sys, os, json, time, uuid, base64, tempfile
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization as fa

now = int(time.time())
key = Ed25519PrivateKey.generate()
payload = {
    "version": 1, "issuer": fa.ISSUER, "audience": fa.AUDIENCE,
    "operation_id": str(uuid.uuid4()), "jti": "b" * 64,
    "approval_id": "test-approval", "audit_id": "test-audit",
    "ip": "8.8.8.8", "ttl": 900, "issued_at": now,
    "token_expires_at": now + 30, "block_expires_at": now + 900
}
signature = key.sign(fa.DOMAIN + fa.canonical_json(payload))
fd, path = tempfile.mkstemp(prefix="fa-test-pub-")
try:
    with os.fdopen(fd, "wb") as f:
        f.write(key.public_key().public_bytes_raw())
    old = fa.PUBLIC_KEY_PATH
    fa.PUBLIC_KEY_PATH = path
    changed = dict(payload)
    changed["ttl"] = 899
    changed["block_expires_at"] = now + 899
    token = json.dumps({
        "payload": changed,
        "signature": base64.b64encode(signature).decode("ascii")
    }, separators=(",", ":")).encode()
    try:
        fa.verify_token(token, now=now)
        print("tampered_signature=ACCEPT")
    except fa.AuthorizationError as exc:
        print("tampered_signature=REJECT:" + str(exc))
    finally:
        fa.PUBLIC_KEY_PATH = old
finally:
    os.unlink(path)
'
