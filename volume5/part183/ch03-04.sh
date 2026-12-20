# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 3: Rejecting Non-Canonical Base64
# Section: 3.3 Checking with the Verification Function
# Run on: LXC401
# Script 4 of chapter 3 in this part

python3 -c '
import sys, json, base64, time, uuid
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization as fa

now = int(time.time())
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
raw = bytes(range(64))
canonical = base64.b64encode(raw).decode("ascii")
pos = len(canonical) - 3
alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
noncanonical = None
for ch in alphabet:
    candidate = canonical[:pos] + ch + canonical[pos + 1:]
    try:
        decoded = base64.b64decode(candidate, validate=True)
    except Exception:
        continue
    if decoded == raw and candidate != canonical:
        noncanonical = candidate
        break
assert noncanonical is not None
for label, signature in (("canonical", canonical), ("noncanonical", noncanonical)):
    token = json.dumps({"payload": payload, "signature": signature}).encode()
    try:
        fa.verify_token(token, now=now)
        result = "ACCEPT"
    except fa.AuthorizationError as exc:
        result = "REJECT:" + str(exc)
    print("{}={}".format(label, result))
'
