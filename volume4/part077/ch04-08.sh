# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 4: Keeping Approval Reasons in the Audit Log
# Section: 4.6 Adding the Column to the Production DB
# Run on: VM 230
# Script 8 of chapter 4 in this part

set -euo pipefail

DB="/opt/ai-defense-manager/data/ai-defense.db"
BACKUP="/root/ai-defense-manager-backups/ai-defense-pre-audit-reason-20261127.db"

echo "===== 1. BACKUP PRESENCE CHECK ====="
test -s "$BACKUP"
echo "BACKUP_PRESENT=YES"

echo
echo "===== 2. APPLY ADDITIVE MIGRATION ====="
DB="$DB" python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

db = Path(os.environ["DB"])
conn = sqlite3.connect(db, timeout=15)
try:
    conn.execute("BEGIN IMMEDIATE")
    columns = {
        row[1] for row in conn.execute("PRAGMA table_info(audit_logs)")
    }
    if "reason" not in columns:
        conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")
        print("MIGRATION=APPLIED")
    else:
        print("MIGRATION=ALREADY_APPLIED")
    conn.commit()
except Exception:
    conn.rollback()
    raise
finally:
    conn.close()
PY

echo
echo "===== 3. VERIFY SCHEMA AND INTEGRITY ====="
DB="$DB" python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

db = Path(os.environ["DB"])
conn = sqlite3.connect(db, timeout=15)
try:
    columns = conn.execute("PRAGMA table_info(audit_logs)").fetchall()
    reason = [row for row in columns if row[1] == "reason"]
    if len(reason) != 1 or reason[0][2].upper() != "TEXT" or reason[0][3] != 0:
        raise SystemExit("SCHEMA_CHECK=FAIL")
    print("REASON_COLUMN=present")
    print("REASON_TYPE=TEXT")
    print("REASON_NULLABLE=YES")

    integrity = conn.execute("PRAGMA integrity_check").fetchone()
    if integrity != ("ok",):
        raise SystemExit("INTEGRITY_CHECK=FAIL")
    print("INTEGRITY_CHECK=PASS")
finally:
    conn.close()
PY

echo
echo "===== 4. DATABASE METADATA ====="
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s bytes' "$DB"

echo
echo "===== 5. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
