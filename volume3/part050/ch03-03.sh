# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 50 — Chapter 3: Fixing the Address the Relay Allows
# Section: 3.3 Fixing One Line and Restarting
# Run on: VM 220
# Script 3 of chapter 3 in this part

echo "===== VM220: UPDATE ALLOWED CLIENT IP ====="

cd /opt/ai-defense-relay || true

echo
echo "--- Create verified backup and update exactly one line ---"

python3 - <<'PY'
from pathlib import Path
from datetime import datetime
import shutil
import hashlib
import os
import sys

src = Path("/opt/ai-defense-relay/relay.py")
backup_dir = Path("/var/backups/ai-defense-relay/20261123-client-ip-1403")
backup = backup_dir / "relay.py"

if not src.is_file():
    print("ERROR: source file missing")
    sys.exit(1)

original = src.read_text(encoding="utf-8")
old = 'ALLOWED_CLIENT = "192.168.0.33"'
new = 'ALLOWED_CLIENT = "192.168.0.221"'

if original.count(old) != 1:
    print(f"ERROR: expected exactly one old setting, found {original.count(old)}")
    sys.exit(1)

if 'ALLOWED_CLIENT = "192.168.0.221"' in original:
    print("ERROR: target setting already exists")
    sys.exit(1)

backup_dir.mkdir(parents=True, exist_ok=False)
shutil.copy2(src, backup)

original_hash = hashlib.sha256(src.read_bytes()).hexdigest()
backup_hash = hashlib.sha256(backup.read_bytes()).hexdigest()

if original_hash != backup_hash:
    print("ERROR: backup hash mismatch; source not changed")
    sys.exit(1)

updated = original.replace(old, new, 1)
compile(updated, str(src), "exec")

tmp = src.with_suffix(".py.tmp")
tmp.write_text(updated, encoding="utf-8")
os.chown(tmp, src.stat().st_uid, src.stat().st_gid)
os.chmod(tmp, src.stat().st_mode)
os.replace(tmp, src)

final = src.read_text(encoding="utf-8")
if final.count(new) != 1 or old in final:
    print("ERROR: post-write verification failed")
    sys.exit(1)

print("BACKUP_PATH=" + str(backup))
print("BACKUP_SHA256=" + backup_hash)
print("ORIGINAL_SHA256=" + original_hash)
print("UPDATED_SHA256=" + hashlib.sha256(src.read_bytes()).hexdigest())
print("CLIENT_IP_CHANGE=192.168.0.33 -> 192.168.0.221")
print("PYTHON_SYNTAX=PASS")
print("FILE_METADATA=" + str(src.stat().st_mode & 0o777))
print("BACKUP_INTEGRITY=PASS")
print("SOURCE_UPDATE=PASS")
PY

PATCH_STATUS=$?
echo "PATCH_EXIT=$PATCH_STATUS"

if [ "$PATCH_STATUS" -eq 0 ]; then
    echo
    echo "--- Restart approved Relay service ---"
    systemctl restart ai-defense-relay.service
    echo "RESTART_EXIT=$?"

    echo
    echo "--- Service state ---"
    systemctl is-active ai-defense-relay.service
    systemctl status ai-defense-relay.service --no-pager -l | head -25

    echo
    echo "--- Listener ---"
    ss -lntp '( sport = :8765 )'

    echo
    echo "--- Final source verification ---"
    grep -n '^ALLOWED_CLIENT' /opt/ai-defense-relay/relay.py
    sha256sum /opt/ai-defense-relay/relay.py
else
    echo "SERVICE_RESTARTED=NO"
fi

echo
echo "WAZUH_INDEXER_REQUEST=NO"
echo "VM230_API_REQUEST=NO"
echo "DATABASE_ACCESSED=NO"
