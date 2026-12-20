# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 10: Adding Validation of the Values Saved
# Section: 10.5 Deploying to Production
# Run on: security-core VM 220 (root)
# Script 7 of chapter 10 in this part

python3 - <<'PY'
import hashlib
import os
import tempfile
from pathlib import Path

target = Path("/usr/local/lib/wazuh-collector/collector.py")
backup = Path(
    "/usr/local/lib/wazuh-collector/"
    "collector.py.backup-before-step330-29g-20261119"
)

expected = "a20159748087c4c26df7103cc5c5314f67a41b5cf56a98c2afea98ce4724bcb3"

def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

assert sha256(target) == expected, "Production file changed"
assert sha256(backup) == expected, "Backup mismatch"

old = '''def save_state(inode, offset):
    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
'''

new = '''def save_state(inode, offset):
    if (
        isinstance(inode, bool)
        or not isinstance(inode, int)
        or not 1 <= inode <= 9223372036854775807
    ):
        raise ValueError("invalid state inode")

    if (
        isinstance(offset, bool)
        or not isinstance(offset, int)
        or not 0 <= offset <= 9223372036854775807
    ):
        raise ValueError("invalid state offset")

    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
'''

source = target.read_text(encoding="utf-8")
assert source.count(old) == 1, "Target block mismatch"

updated = source.replace(old, new)
metadata = target.stat()

fd, temporary = tempfile.mkstemp(
    prefix=".collector-step330-29h-",
    dir=str(target.parent),
)

try:
    os.fchown(fd, metadata.st_uid, metadata.st_gid)
    os.fchmod(fd, metadata.st_mode & 0o7777)

    with os.fdopen(fd, "w", encoding="utf-8") as output:
        output.write(updated)
        output.flush()
        os.fsync(output.fileno())

    os.replace(temporary, target)

    directory_fd = os.open(target.parent, os.O_DIRECTORY)
    try:
        os.fsync(directory_fd)
    finally:
        os.close(directory_fd)

except Exception:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print("PASS: production patch installed")
print("SHA256:", sha256(target))
print("OWNER:", target.stat().st_uid, target.stat().st_gid)
print("MODE:", oct(target.stat().st_mode & 0o7777))
PY

python3 -m py_compile /usr/local/lib/wazuh-collector/collector.py
