set -euo pipefail

BACKUP_DIR=/var/backups/ai-defense-manager/daily
install -d -o root -g root -m 700 "$BACKUP_DIR"

cat > /usr/local/sbin/ai-defense-db-backup <<'PY'
#!/usr/bin/env python3
import fcntl
import os
import sqlite3
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

SOURCE = Path('/opt/ai-defense-manager/data/ai-defense.db')
BACKUP_DIR = Path('/var/backups/ai-defense-manager/daily')
REQUIRED_TABLES = {
    'action_approvals', 'action_proposals', 'analysis_evidence',
    'analysis_runs', 'api_tokens', 'audit_logs',
    'dependency_monitor_history', 'dependency_monitor_state',
    'execution_records', 'notification_outbox',
}

def main():
    if not SOURCE.is_file():
        raise RuntimeError('source_database_missing')

    BACKUP_DIR.mkdir(parents=True, exist_ok=True)
    os.chmod(BACKUP_DIR, 0o700)

    with (BACKUP_DIR / '.backup.lock').open('a') as lock:
        os.chmod(lock.name, 0o600)
        fcntl.flock(lock, fcntl.LOCK_EX)

        stamp = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ')
        final_path = BACKUP_DIR / f'ai-defense-{stamp}.db'
        temp_path = BACKUP_DIR / f'.{final_path.name}.{os.getpid()}.tmp'
        source = destination = None

        try:
            source_uri = SOURCE.resolve().as_uri() + '?mode=ro'
            source = sqlite3.connect(source_uri, uri=True, timeout=30)
            destination = sqlite3.connect(temp_path, timeout=30)

            source.backup(destination, pages=256, sleep=0.05)

            integrity = destination.execute(
                'PRAGMA integrity_check'
            ).fetchone()[0]
            if integrity != 'ok':
                raise RuntimeError('backup_integrity_check_failed')

            tables = {
                row[0] for row in destination.execute(
                    "SELECT name FROM sqlite_master WHERE type='table'"
                )
            }
            missing = REQUIRED_TABLES - tables
            if missing:
                raise RuntimeError(
                    'backup_missing_required_tables:' + ','.join(sorted(missing))
                )

            destination.close()
            destination = None
            source.close()
            source = None

            os.chmod(temp_path, 0o600)
            with temp_path.open('r+b') as handle:
                os.fsync(handle.fileno())

            os.replace(temp_path, final_path)

            dir_fd = os.open(
                BACKUP_DIR, os.O_RDONLY | getattr(os, 'O_DIRECTORY', 0)
            )
            try:
                os.fsync(dir_fd)
            finally:
                os.close(dir_fd)

            cutoff = time.time() - 14 * 86400
            removed = 0
            for old in BACKUP_DIR.glob('ai-defense-*.db'):
                if old != final_path and old.stat().st_mtime < cutoff:
                    old.unlink()
                    removed += 1

            print('BACKUP_STATUS=ok')
            print(f'BACKUP_FILE={final_path}')
            print(f'BACKUP_SIZE_BYTES={final_path.stat().st_size}')
            print('RETENTION_DAYS=14')
            print(f'OLD_BACKUPS_REMOVED={removed}')

        finally:
            if destination is not None:
                destination.close()
            if source is not None:
                source.close()
            if temp_path.exists():
                temp_path.unlink()

if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        print('BACKUP_STATUS=error')
        print(f'ERROR_TYPE={type(exc).__name__}')
        print(f'ERROR_CODE={str(exc)[:160]}')
        sys.exit(1)
PY

chmod 700 /usr/local/sbin/ai-defense-db-backup
chown root:root /usr/local/sbin/ai-defense-db-backup

cat > /etc/systemd/system/ai-defense-db-backup.service <<'UNIT'
[Unit]
Description=AI Defense Manager SQLite Online Backup
After=local-fs.target

[Service]
Type=oneshot
User=root
Group=root
UMask=0077
ExecStart=/usr/local/sbin/ai-defense-db-backup
TimeoutStartSec=300s
NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
ReadOnlyPaths=/opt/ai-defense-manager/data
ReadWritePaths=/var/backups/ai-defense-manager/daily
UNIT

cat > /etc/systemd/system/ai-defense-db-backup.timer <<'UNIT'
[Unit]
Description=Daily AI Defense Manager SQLite Backup

[Timer]
OnCalendar=*-*-* 02:15:00 Asia/Tokyo
Persistent=true
AccuracySec=1min
Unit=ai-defense-db-backup.service

[Install]
WantedBy=timers.target
UNIT

echo "===== SYSTEMD UNIT VALIDATION ====="
systemd-analyze verify \
  /etc/systemd/system/ai-defense-db-backup.service \
  /etc/systemd/system/ai-defense-db-backup.timer

systemctl daemon-reload

echo
echo "===== INITIAL BACKUP RUN ====="
systemctl start ai-defense-db-backup.service

echo
echo "===== ENABLE DAILY TIMER ====="
systemctl enable --now ai-defense-db-backup.timer

echo
echo "===== INITIAL BACKUP RESULT ====="
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-db-backup.service -n 12 --no-pager

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-db-backup.timer
systemctl is-active ai-defense-db-backup.timer
systemctl list-timers ai-defense-db-backup.timer --no-pager

echo
echo "===== BACKUP FILES ====="
find "$BACKUP_DIR" -maxdepth 1 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM %s bytes %m %u:%g %f\n' | sort -r
