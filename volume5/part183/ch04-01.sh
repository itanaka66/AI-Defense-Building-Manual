# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 4: Trying Verification with Temporary Keys
# Section: 4.1 Valid Signatures and Tampering
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 -c '
import sys, os, json, time, uuid, base64, tempfile
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization as fa

now = int(time.time())
private_key = Ed25519PrivateKey.generate()
public_key = private_key.public_key().public_bytes_raw()
payload = {
    "version": 1,
    "issuer": fa.ISSUER,
    "audience": fa.AUDIENCE,
    "operation_id": str(uuid.uuid4()),
    "jti": "a" * 64,
    "approval_id": "test-approval",
    "audit_id": "test-audit",
    "ip": "8.8.8.8",
    "ttl": 900,
    "issued_at": now,
    "token_expires_at": now + 30,
    "block_expires_at": now + 900
}
canonical_json = fa.canonical_json(payload)
signature = private_key.sign(fa.DOMAIN + canonical_json)
canonical_b64 = base64.b64encode(signature).decode("ascii")
fd, key_path = tempfile.mkstemp(prefix="fa-test-pub-")
try:
    with os.fdopen(fd, "wb") as f:
        f.write(public_key)
    old_path = fa.PUBLIC_KEY_PATH
    fa.PUBLIC_KEY_PATH = key_path
    def check(label, body):
        try:
            fa.verify_token(json.dumps(body, separators=(",", ":")).encode(), now=now)
            print(label + "=ACCEPT")
        except fa.AuthorizationError as exc:
            print(label + "=REJECT:" + str(exc))
    check("valid_signature", {"payload": payload, "signature": canonical_b64})
    changed = dict(payload)
    changed["ttl"] = 899
    check("tampered_payload", {"payload": changed, "signature": canonical_b64})
    pos = len(canonical_b64) - 3
    alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    noncanonical = None
    for ch in alphabet:
        candidate = canonical_b64[:pos] + ch + canonical_b64[pos + 1:]
        try:
            decoded = base64.b64decode(candidate, validate=True)
        except Exception:
            continue
        if decoded == signature and candidate != canonical_b64:
            noncanonical = candidate
            break
    if noncanonical is None:
        print("noncanonical_signature=NOT_GENERATED")
    else:
        check("noncanonical_signature", {"payload": payload, "signature": noncanonical})
    check("invalid_signature_length", {"payload": payload, "signature": base64.b64encode(b"x" * 63).decode("ascii")})
    fa.PUBLIC_KEY_PATH = old_path
finally:
    try:
        os.unlink(key_path)
    except FileNotFoundError:
        pass
'
