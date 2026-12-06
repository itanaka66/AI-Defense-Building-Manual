cd /opt/ai-defense-manager

echo "===== DATABASE FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %s %n' \
  data/ai-defense.db \
  data/ai-defense.db-wal \
  data/ai-defense.db-shm 2>/dev/null

echo
echo "===== DATABASE JOURNAL MODE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

p = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = p.resolve().as_uri() + "?mode=ro"
con = sqlite3.connect(uri, uri=True, timeout=5)
try:
    print("JOURNAL_MODE:", con.execute("PRAGMA journal_mode").fetchone()[0])
    print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
    print("PAGE_COUNT:", con.execute("PRAGMA page_count").fetchone()[0])
    print("FREELIST_COUNT:", con.execute("PRAGMA freelist_count").fetchone()[0])
finally:
    con.close()
PY

echo
echo "===== BACKUP HISTORY ====="
journalctl -u ai-defense-db-backup.service \
  --no-pager -n 30 -o short-iso
