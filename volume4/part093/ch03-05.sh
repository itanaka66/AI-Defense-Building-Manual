# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.3 Owners of the WAL and SHM Files
# Run on: VM 230
# Script 5 of chapter 3 in this part

echo "===== BACKUP INDEPENDENT INTEGRITY ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
p = "/var/backups/ai-defense-manager/daily/ai-defense-20261127T201901Z.db"
c = sqlite3.connect("file:" + p + "?mode=ro", uri=True)
print("INTEGRITY:", c.execute("PRAGMA integrity_check").fetchone()[0])
tables = {r[0] for r in c.execute(
    "SELECT name FROM sqlite_master WHERE type='table'"
)}
print("TABLE_COUNT:", len(tables))
print("REQUIRED_TABLES_PRESENT:", {
    "dependency_monitor_history", "dependency_monitor_state",
    "execution_records", "notification_outbox"
}.issubset(tables))
c.close()
PY

echo
echo "===== DATABASE SIDE FILES ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /opt/ai-defense-manager/data/ai-defense.db*

echo
echo "===== PROCESSES USING DATABASE FILES ====="
fuser -v /opt/ai-defense-manager/data/ai-defense.db* 2>&1 || true

echo
echo "===== APPLICATION SERVICE STATE ====="
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p User -p Group --no-pager

echo
echo "===== BACKUP TIMER STATE ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
