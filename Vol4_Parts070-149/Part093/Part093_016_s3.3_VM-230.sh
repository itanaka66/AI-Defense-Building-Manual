set -e

echo "===== RUN BACKUP SERVICE ====="
systemctl start ai-defense-db-backup.service
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus --no-pager

echo
echo "===== LATEST BACKUP ====="
latest="$(find /var/backups/ai-defense-manager/daily \
  -maxdepth 1 -type f -name 'ai-defense-*.db' \
  -printf '%T@ %p\n' | sort -nr | head -1 | cut -d' ' -f2-)"
test -n "$latest"
stat -c '%A %a %U:%G %s bytes %n' "$latest"

echo
echo "===== INDEPENDENT BACKUP VALIDATION ====="
BACKUP_FILE="$latest" /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os, sqlite3
p = os.environ["BACKUP_FILE"]
c = sqlite3.connect("file:" + p + "?mode=ro", uri=True)
print("INTEGRITY:", c.execute("PRAGMA integrity_check").fetchone()[0])
tables = {r[0] for r in c.execute(
    "SELECT name FROM sqlite_master WHERE type='table'"
)}
required = {
    'action_approvals', 'action_proposals', 'analysis_evidence',
    'analysis_runs', 'api_tokens', 'audit_logs',
    'dependency_monitor_history', 'dependency_monitor_state',
    'execution_records', 'notification_outbox',
}
print("TABLE_COUNT:", len(tables))
print("REQUIRED_TABLES_PRESENT:", required.issubset(tables))
print("MISSING_TABLES:", sorted(required - tables))
c.close()
PY

echo
echo "===== DATABASE SIDE FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %s %n' /opt/ai-defense-manager/data/ai-defense.db*

echo
echo "===== TIMER STILL DISABLED ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
