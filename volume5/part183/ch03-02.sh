# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 3: Rejecting Non-Canonical Base64
# Section: 3.2 Fixing
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 -c '
import os, shutil, tempfile
path = "/usr/local/libexec/firewall_authorization.py"
backup = path + ".pre-canonical-base64-20261213"
with open(path, "r", encoding="utf-8") as f:
    source = f.read()
old = """    if len(signature) != 64:
        raise AuthorizationError("invalid_signature_length")

    try:
"""
new = """    if len(signature) != 64:
        raise AuthorizationError("invalid_signature_length")

    if base64.b64encode(signature).decode("ascii") != signature_text:
        raise AuthorizationError("noncanonical_signature")

    try:
"""
if source.count(old) != 1:
    raise SystemExit("ABORT: target block count is not exactly one")
if os.path.exists(backup):
    raise SystemExit("ABORT: backup already exists: " + backup)
st = os.stat(path)
shutil.copy2(path, backup)
fd, temp = tempfile.mkstemp(prefix=".firewall_authorization.", dir=os.path.dirname(path))
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(source.replace(old, new, 1))
        f.flush()
        os.fsync(f.fileno())
    os.chmod(temp, st.st_mode)
    os.chown(temp, st.st_uid, st.st_gid)
    os.replace(temp, path)
except Exception:
    if os.path.exists(temp):
        os.unlink(temp)
    raise
print("source_updated=True")
print("backup=" + backup)
'
