# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 244 — Chapter 1: A Dedicated Test Key for Authorization
# Run on: VM 230
# Script 1 of chapter 1 in this part

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
import base64
import hashlib
import os

directory = Path("/etc/ai-defense-manager/credentials")
private_path = directory / "firewall-authorization-test-ed25519.pem"
public_path = directory / "firewall-authorization-test-ed25519.pub"

if not directory.is_dir():
    raise SystemExit("ERROR: credentials directory missing")
if private_path.exists() or public_path.exists():
    raise SystemExit("ERROR: test key path already exists; no files changed")

key = Ed25519PrivateKey.generate()
private_bytes = key.private_bytes(
    encoding=serialization.Encoding.PEM,
    format=serialization.PrivateFormat.PKCS8,
    encryption_algorithm=serialization.NoEncryption(),
)
public_raw = key.public_key().public_bytes(
    encoding=serialization.Encoding.Raw,
    format=serialization.PublicFormat.Raw,
)
public_bytes = base64.b64encode(public_raw) + b"\n"

created = []
try:
    for path, data, mode in (
        (private_path, private_bytes, 0o600),
        (public_path, public_bytes, 0o644),
    ):
        fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, mode)
        created.append(path)
        with os.fdopen(fd, "wb") as f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        os.chown(path, 999, 988)
        os.chmod(path, mode)
except Exception:
    for path in created:
        path.unlink(missing_ok=True)
    raise

print("TEST_AUTH_KEYPAIR_CREATED")
print("private_owner=999:988 mode=600")
print("public_owner=999:988 mode=644")
print("public_raw_bytes=", len(public_raw))
print("public_raw_sha256=", hashlib.sha256(public_raw).hexdigest())
PY
