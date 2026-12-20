# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.4 Checking, Then Enabling the Timer
# Run on: VM 230
# Script 10 of chapter 3 in this part

set -e

echo "===== SELECT LATEST BACKUP ====="
latest="$(find /var/backups/ai-defense-manager/daily \
  -maxdepth 1 -type f -name 'ai-defense-*.db' \
  -printf '%T@ %p\n' | sort -nr | head -1 | cut -d' ' -f2-)"
test -n "$latest"
stat -c '%A %a %U:%G %s bytes %n' "$latest"

echo
echo "===== INDEPENDENT VALIDATION ====="
BACKUP_FILE="$latest" /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os, sqlite3, sys
p = os.environ["BACKUP_FILE"]
c = sqlite3.connect("file:" + p + "?mode=ro", uri=True)
integrity = c.execute("PRAGMA integrity_check").fetchone()[0]
tables = {r[0] for r in c.execute(
    "SELECT name FROM sqlite_master WHERE type='table'"
)}
required = {
    'action_approvals', 'action_proposals', 'analysis_evidence',
    'analysis_runs', 'api_tokens', 'audit_logs',
    'dependency_monitor_history', 'dependency_monitor_state',
    'execution_records', 'notification_outbox',
}
print("INTEGRITY:", integrity)
print("TABLE_COUNT:", len(tables))
print("REQUIRED_TABLES_PRESENT:", required.issubset(tables))
print("MISSING_TABLES:", sorted(required - tables))
c.close()
if integrity != "ok" or not required.issubset(tables):
    sys.exit("BACKUP_VALIDATION_FAILED")
PY

echo
echo "===== VERIFY PERMISSIONS ====="
stat -c '%A %a %U:%G %n' \
  /var/backups/ai-defense-manager/daily \
  "$latest" \
  /opt/ai-defense-manager/data/ai-defense.db*

echo
echo "===== ENABLE DAILY TIMER ====="
systemctl enable --now ai-defense-db-backup.timer

echo
echo "===== TIMER STATUS ====="
systemctl is-enabled ai-defense-db-backup.timer
systemctl is-active ai-defense-db-backup.timer
systemctl list-timers ai-defense-db-backup.timer --no-pager
