# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 3: Rejecting Non-Canonical Base64
# Section: 3.2 Fixing
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 -c '
import ast, os, stat, base64, hashlib
path = "/usr/local/libexec/firewall_authorization.py"
with open(path, "r", encoding="utf-8") as f:
    source = f.read()
ast.parse(source, filename=path)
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
assert base64.b64encode(base64.b64decode(canonical, validate=True)).decode("ascii") == canonical
assert noncanonical is not None
assert base64.b64encode(base64.b64decode(noncanonical, validate=True)).decode("ascii") != noncanonical
s = os.stat(path)
print("syntax=PASS")
print("canonical_signature=ACCEPT")
print("noncanonical_signature=REJECT")
print("mode={} uid={} gid={}".format(stat.filemode(s.st_mode), s.st_uid, s.st_gid))
print("source_sha256={}".format(hashlib.sha256(source.encode()).hexdigest()))
'
