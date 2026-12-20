# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 3: Applying It to the Production File
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import ast
import hashlib
import os
import pathlib
import stat
import tempfile

source = pathlib.Path("/usr/local/libexec/firewall_authorization_db.py")
candidate = pathlib.Path("/tmp/firewall_authorization_db.schema-candidate.py")
backup = pathlib.Path("/usr/local/libexec/firewall_authorization_db.py.pre-claim-schema-validation")

assert backup.is_file(), "BACKUP_MISSING"
assert candidate.is_file(), "CANDIDATE_MISSING"

text = candidate.read_text()
ast.parse(text)

original_stat = source.stat()
fd, temporary = tempfile.mkstemp(
    prefix=".firewall_authorization_db.",
    dir=str(source.parent)
)
try:
    with os.fdopen(fd, "w") as stream:
        stream.write(text)
        stream.flush()
        os.fsync(stream.fileno())
    os.chown(temporary, original_stat.st_uid, original_stat.st_gid)
    os.chmod(temporary, stat.S_IMODE(original_stat.st_mode))
    os.replace(temporary, source)
finally:
    if os.path.exists(temporary):
        os.unlink(temporary)

ast.parse(source.read_text())
current = source.stat()
assert stat.S_IMODE(current.st_mode) == 0o600, "MODE_MISMATCH"
assert current.st_uid == 0 and current.st_gid == 0, "OWNER_MISMATCH"

print("SOURCE_UPDATE_PASS")
print("AST_PARSE_PASS")
print("MODE", oct(stat.S_IMODE(current.st_mode)))
print("OWNER", current.st_uid, current.st_gid)
print("SHA256", hashlib.sha256(source.read_bytes()).hexdigest())
print("BACKUP_SHA256", hashlib.sha256(backup.read_bytes()).hexdigest())
PY
