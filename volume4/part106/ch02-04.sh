# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 106 — Chapter 2: Adding executor_principal_id
# Section: 2.2 Applying It to the Shadow DB
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow DB
# Purpose: create a consistent backup before applying the migration
# Changes: create a new shadow backup file. Original DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3

source_path = "data/ai-defense-shadow.db"
backup_path = "data/ai-defense-shadow.pre-executor-principal.db"

if os.path.exists(backup_path):
    raise SystemExit("BACKUP_ALREADY_EXISTS; refusing to overwrite")

source = sqlite3.connect(source_path)
backup = sqlite3.connect(backup_path)

try:
    source.backup(backup)
    result = backup.execute("PRAGMA integrity_check").fetchone()[0]
    count = backup.execute(
        "SELECT COUNT(*) FROM execution_records"
    ).fetchone()[0]
    print("BACKUP_INTEGRITY:", result)
    print("BACKUP_EXECUTION_RECORDS:", count)
finally:
    backup.close()
    source.close()

if result != "ok":
    raise SystemExit("BACKUP_INTEGRITY_FAILED")
print("BACKUP_CREATED:", backup_path)
PY
