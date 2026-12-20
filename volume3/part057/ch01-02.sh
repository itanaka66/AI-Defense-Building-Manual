# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 1: Checks and Copies Before the Change
# Section: 1.2 Copying the Application and the DB
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API AUTH IMPLEMENTATION PRECHANGE BACKUP ====="

BACKUP_DIR="/var/backups/ai-defense-manager/api-auth-20261124"

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

echo
echo "--- 1. Backup application source ---"
tar --exclude='./venv' --exclude='./data' --exclude='./.git' \
    -czf "$BACKUP_DIR/application-source.tar.gz" \
    app requirements.lock

echo
echo "--- 2. Create consistent SQLite backup ---"
./venv/bin/python - "$BACKUP_DIR/ai-defense.db" <<'PY'
import sqlite3
import sys
from pathlib import Path

source = Path("/opt/ai-defense-manager/data/ai-defense.db")
target = Path(sys.argv[1])

src = sqlite3.connect(f"file:{source}?mode=ro", uri=True)
dst = sqlite3.connect(target)

try:
    src.backup(dst)
    result = dst.execute("PRAGMA integrity_check").fetchone()[0]
    print("BACKUP_INTEGRITY_CHECK=", result)
    print("BACKUP_TABLE_COUNT=", dst.execute(
        "SELECT count(*) FROM sqlite_master WHERE type='table'"
    ).fetchone()[0])
finally:
    dst.close()
    src.close()
PY

echo
echo "--- 3. Restrict backup permissions ---"
chown -R root:root "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
chmod 600 "$BACKUP_DIR"/*

echo
echo "--- 4. Backup hashes ---"
cd "$BACKUP_DIR"
sha256sum application-source.tar.gz ai-defense.db | tee SHA256SUMS
sha256sum -c SHA256SUMS

echo
echo "--- 5. Backup metadata ---"
stat -c '%A %U:%G %s bytes %n' "$BACKUP_DIR" "$BACKUP_DIR"/*

echo
echo "SOURCE_DATABASE_MODIFIED=NO"
echo "SOURCE_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
