# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 244 — Chapter 1: A Dedicated Test Key for Authorization
# Run on: LXC401
# Script 4 of chapter 1 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("firewall_authorization.py")
backup = Path("firewall_authorization.py.pre-test-key")
old = 'PUBLIC_KEY_PATH = "/etc/firewall-executor/authorization-ed25519.pub"'
new = 'PUBLIC_KEY_PATH = "/etc/firewall-executor-test/authorization-ed25519.pub"'

source = path.read_text()
if source.count(old) != 1:
    raise SystemExit("ERROR: expected exactly one target; no changes made")
if backup.exists():
    raise SystemExit("ERROR: backup already exists; no changes made")

ast.parse(source)
updated = source.replace(old, new, 1)
ast.parse(updated)

st = path.stat()
shutil.copy2(path, backup)
fd, temp_name = tempfile.mkstemp(prefix=".firewall_authorization.", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())
    os.chown(temp_name, st.st_uid, st.st_gid)
    os.chmod(temp_name, st.st_mode & 0o7777)
    os.replace(temp_name, path)
except Exception:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    shutil.copy2(backup, path)
    raise

print("TEST_AUTH_PUBLIC_KEY_PATH_UPDATED")
print("backup=", backup)
print("new_path_count=", updated.count(new))
print("AST_PARSE_PASS")
print("owner_uid_gid=", st.st_uid, st.st_gid)
print("mode=", oct(st.st_mode & 0o7777))
PY
