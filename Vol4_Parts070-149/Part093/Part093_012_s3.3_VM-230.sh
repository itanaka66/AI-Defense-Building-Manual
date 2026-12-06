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
