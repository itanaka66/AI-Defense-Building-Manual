# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 5: Creating the Outbox in the Production DB
# Section: 5.1 Prior Checks and a Backup
# Run on: VM 230
# Script 2 of chapter 5 in this part

cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3
from datetime import datetime
from pathlib import Path

source = Path("/opt/ai-defense-manager/data/ai-defense.db")
stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
backup = Path(f"/root/ai-defense.db.pre-notification-{stamp}")

if not source.is_file():
    raise SystemExit("ABORT: source DB missing")
if backup.exists():
    raise SystemExit("ABORT: backup destination already exists")

with sqlite3.connect(f"file:{source}?mode=ro", uri=True) as src:
    before = {}
    for table in (
        "dependency_monitor_history",
        "dependency_monitor_state",
        "audit_logs",
    ):
        before[table] = src.execute(
            f'SELECT COUNT(*) FROM "{table}"'
        ).fetchone()[0]

    with sqlite3.connect(backup) as dst:
        src.backup(dst)
        dst.commit()

os.chmod(backup, 0o600)

with sqlite3.connect(f"file:{backup}?mode=ro", uri=True) as check:
    integrity = check.execute("PRAGMA integrity_check").fetchone()[0]
    after = {
        table: check.execute(
            f'SELECT COUNT(*) FROM "{table}"'
        ).fetchone()[0]
        for table in before
    }

print("BACKUP_PATH:", backup)
print("BACKUP_SIZE_BYTES:", backup.stat().st_size)
print("BACKUP_MODE:", oct(backup.stat().st_mode & 0o777))
print("INTEGRITY_CHECK:", integrity)
print("SOURCE_COUNTS:", before)
print("BACKUP_COUNTS:", after)
print("COUNTS_MATCH:", before == after)

if integrity != "ok" or before != after:
    raise SystemExit("BACKUP VERIFICATION FAILED")
print("BACKUP_VERIFICATION=PASS")
PY
