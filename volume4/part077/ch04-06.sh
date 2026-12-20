# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 4: Keeping Approval Reasons in the Audit Log
# Section: 4.5 Taking a Backup Before the Migration
# Run on: VM 230
# Script 6 of chapter 4 in this part

set -euo pipefail

SRC="/opt/ai-defense-manager/data/ai-defense.db"
BACKUP_DIR="/root/ai-defense-manager-backups"
DEST="${BACKUP_DIR}/ai-defense-pre-audit-reason-20261127.db"

echo "===== 1. BACKUP DESTINATION CHECK ====="
if [ ! -f "$SRC" ]; then
  echo "ERROR: source database not found"
  exit 1
fi
if [ -e "$DEST" ]; then
  echo "ERROR: backup destination already exists; refusing overwrite"
  exit 1
fi

install -d -o root -g root -m 0700 "$BACKUP_DIR"

echo
echo "===== 2. SQLITE ONLINE BACKUP ====="
SRC="$SRC" DEST="$DEST" python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

src = Path(os.environ["SRC"])
dest = Path(os.environ["DEST"])

source_uri = src.resolve().as_uri() + "?mode=ro"
source = sqlite3.connect(source_uri, uri=True)
target = None

try:
    # Create the destination exclusively; never overwrite an existing file.
    fd = os.open(dest, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    os.close(fd)
    target = sqlite3.connect(dest)
    source.backup(target)
    target.commit()

    result = target.execute("PRAGMA integrity_check").fetchone()
    if result != ("ok",):
        raise RuntimeError("Backup integrity check failed")
    print("SQLITE_BACKUP=SUCCESS")
    print("BACKUP_INTEGRITY_CHECK=PASS")
finally:
    if target is not None:
        target.close()
    source.close()
PY

chmod 0600 "$DEST"
chown root:root "$DEST"

echo
echo "===== 3. BACKUP METADATA ====="
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes' "$DEST"
stat -c 'DIRECTORY=%n OWNER=%U:%G MODE=%a' "$BACKUP_DIR"

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
