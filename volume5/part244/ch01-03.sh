# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 244 — Chapter 1: A Dedicated Test Key for Authorization
# Run on: LXC401
# Script 3 of chapter 1 in this part

python3 - <<'PY'
from pathlib import Path
import base64
import hashlib
import os

encoded = b"em9RSVltZ1RoeUwwa0lpMDUrc3VsNEFUZGljM3pQekxRbmdpMFVEOE91OD0K"
public_file = base64.b64decode(encoded, validate=True)
public_raw = base64.b64decode(public_file.strip(), validate=True)

expected = "ec9cdfade743391852b0effe9dc3ea734aff0f98a7de1c0fe350c878360b4c16"
actual = hashlib.sha256(public_raw).hexdigest()

if len(public_raw) != 32 or actual != expected:
    raise SystemExit("ERROR: public key validation failed")

path = Path("/etc/firewall-executor-test/authorization-ed25519.pub")
if path.exists():
    raise SystemExit("ERROR: destination exists; no files changed")

fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
with os.fdopen(fd, "wb") as f:
    f.write(public_raw)
    f.flush()
    os.fsync(f.fileno())
os.chown(path, 0, 0)
os.chmod(path, 0o600)

print("TEST_AUTH_PUBLIC_KEY_INSTALLED")
print("size=", path.stat().st_size)
print("sha256=", actual)
print("owner=root:root mode=600")
PY
