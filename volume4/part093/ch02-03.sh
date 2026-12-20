# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 2: The Current State of Backups
# Run on: VM 230
# Script 3 of chapter 2 in this part

set -euo pipefail

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

paths = [
    ("CURRENT", Path("/opt/ai-defense-manager/data/ai-defense.db")),
    ("BACKUP_20261127_0439", Path("/root/ai-defense-manager-backups/ai-defense-pre-execution-records-20261127.db")),
    ("BACKUP_20261127_0405", Path("/root/ai-defense-manager-backups/ai-defense-pre-audit-reason-20261127.db")),
    ("BACKUP_20261124", Path("/var/backups/ai-defense-manager/api-auth-20261124/ai-defense.db")),
]

for label, path in paths:
    print(f"\n===== {label} =====")
    if not path.is_file():
        print("MISSING")
        continue
    print(f"SIZE_BYTES: {path.stat().st_size}")
    uri = path.resolve().as_uri() + "?mode=ro"
    try:
        conn = sqlite3.connect(uri, uri=True, timeout=5)
        print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
        print("JOURNAL_MODE:", conn.execute("PRAGMA journal_mode").fetchone()[0])
        tables = [
            row[0] for row in conn.execute(
                "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
            )
        ]
        print("TABLE_COUNT:", len(tables))
        print("TABLES:", ", ".join(tables))
        conn.close()
    except Exception as exc:
        print("READ_ERROR:", type(exc).__name__)
PY

echo
echo "===== FILESYSTEM CAPACITY ====="
df -h /opt/ai-defense-manager /var/backups /root

echo
echo "===== SQLITE BACKUP TOOL AVAILABILITY ====="
command -v sqlite3 || true
