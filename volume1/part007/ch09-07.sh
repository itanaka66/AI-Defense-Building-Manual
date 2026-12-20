# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 9: Failures When Saving the State, and a File Descriptor Fix
# Section: 9.6 Deploying the Fix to Production
# Run on: security-core VM 220 (root)
# Script 7 of chapter 9 in this part

python3 - <<'PY'
import os
import tempfile
from pathlib import Path

target = Path("/usr/local/lib/wazuh-collector/collector.py")
backup = Path(
    "/usr/local/lib/wazuh-collector/"
    "collector.py.backup-before-step330-28d-20261119"
)

expected = "df4a9ff6c55767851bf9c9831c1d96862e876a4f030d52aa9e394224e51d0a3e"

import hashlib

def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

assert sha256(target) == expected, "Production file changed unexpectedly"
assert sha256(backup) == expected, "Backup hash mismatch"

old = '''        os.fchmod(fd, 0o600)

        with os.fdopen(fd, "w", encoding="utf-8") as output:
            json.dump(
                {"inode": inode, "offset": offset},
                output,
            )
            output.flush()
            os.fsync(output.fileno())
'''

new = '''        with os.fdopen(fd, "w", encoding="utf-8") as output:
            os.fchmod(output.fileno(), 0o600)
            json.dump(
                {"inode": inode, "offset": offset},
                output,
            )
            output.flush()
            os.fsync(output.fileno())
'''

source = target.read_text(encoding="utf-8")
assert source.count(old) == 1, "Target code block mismatch"
updated = source.replace(old, new)

metadata = target.stat()
fd, temporary = tempfile.mkstemp(
    prefix=".collector-step330-28g-",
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
