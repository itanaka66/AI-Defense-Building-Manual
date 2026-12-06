# Run on: ai-defense-manager VM
# Run as: root
# Purpose: take and verify a backup of the shadow DB before migration
# Changes: creates a new shadow DB backup file. The original DB is not changed

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

source = Path("/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db")
backup = source.with_name("ai-defense-shadow.db.pre-audit-principal-migration")

if not source.is_file():
    raise SystemExit(f"Shadow DBが見つかりません: {source}")
if backup.exists():
    raise SystemExit(f"バックアップが既に存在するため中止: {backup}")

src = sqlite3.connect(str(source))
dst = sqlite3.connect(str(backup))
try:
    integrity = src.execute("PRAGMA integrity_check").fetchone()[0]
    if integrity != "ok":
        raise SystemExit(f"元DBの整合性エラー: {integrity}")

    src.backup(dst)

    backup_integrity = dst.execute("PRAGMA integrity_check").fetchone()[0]
    if backup_integrity != "ok":
        raise SystemExit(f"バックアップの整合性エラー: {backup_integrity}")
finally:
    dst.close()
    src.close()

print("BACKUP=OK")
print(f"PATH={backup}")
print(f"SIZE={backup.stat().st_size}")
PY
