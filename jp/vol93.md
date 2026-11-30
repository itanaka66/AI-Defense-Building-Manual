---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第93部　DB の日次のバックアップ"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第93部です。第92部で、通知のワーカーを本番で動かしました。ここでは、まず通知の運用を調べ、次に AI Defense Manager の SQLite の DB を毎日バックアップする仕組みを作ります（第84部で、DB のバックアップが無いことが分かっていました）。

| 項目 | 設定 |
|---|---|
| 方式 | Python の `sqlite3.Connection.backup()`（SQLite のオンラインのバックアップ） |
| 実行の時刻 | 毎日 02:15（日本時間） |
| 保存先 | `/var/backups/ai-defense-manager/daily/` |
| 権限 | root だけ（ディレクトリ `700`、ファイル `600`） |
| 検証 | バックアップのあとに `integrity_check` と必須の表の確認 |
| 世代 | 14日分を残す |
| 実行の管理 | 専用の systemd のサービスとタイマー |

本番の DB は読み取り専用で開き、内容は変えません。FSS・見張り・通知のワーカーにも触れません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　通知の運用を調べる

> **実行先：VM 230**

```bash
set -euo pipefail

echo "===== NOTIFICATION WORKER TIMER ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer
systemctl list-timers ai-defense-notification-worker.timer --no-pager

echo
echo "===== WORKER RECENT EXECUTIONS ====="
journalctl -u ai-defense-notification-worker.service \
  --since "30 minutes ago" --no-pager -o short-iso \
  | tail -60

echo
echo "===== WORKER ERROR SUMMARY ====="
journalctl -u ai-defense-notification-worker.service \
  --since "24 hours ago" --no-pager -o cat \
  | grep -Ei 'Traceback|ERROR|failed|dead_letter|unconfirmed' \
  || echo "NO_MATCHING_ERROR_LINES"

echo
echo "===== OUTBOX AUDIT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print("STATUS_COUNTS:")
    for row in conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """):
        print(row)

    print("RECENT_EVENTS:")
    for row in conn.execute("""
        SELECT id, event_type, dependency, status, attempts,
               available_at, sent_at, last_error
        FROM notification_outbox
        ORDER BY id DESC LIMIT 10
    """):
        print(row)

    print("PENDING_OR_SENDING:",
          conn.execute("""
              SELECT COUNT(*) FROM notification_outbox
              WHERE status IN ('pending', 'sending')
          """).fetchone()[0])

    print("DEAD_LETTER_COUNT:",
          conn.execute("""
              SELECT COUNT(*) FROM notification_outbox
              WHERE status = 'dead_letter'
          """).fetchone()[0])

    print("INTEGRITY:",
          conn.execute("PRAGMA integrity_check").fetchone()[0])
PY

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer
systemctl show ai-defense-dependency-monitor.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp --no-pager
```

| 項目 | 結果 |
|---|---|
| ワーカーの定期の実行 | 確かめた4回すべて `status=ok` |
| 送信の失敗・未確定 | 0件 |
| Outbox | 送った2件、未処理0件 |
| Dead Letter | 0件 |
| SQLite | `integrity_check = ok` |

# 第2章　バックアップの今の状態

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE RELATED TIMERS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'ai-defense|backup|fss|sqlite' || true

echo
echo "===== BACKUP RELATED SERVICES ====="
systemctl list-unit-files --type=service --no-pager \
  | grep -Ei 'ai-defense|backup|fss|sqlite' || true

echo
echo "===== BACKUP DIRECTORIES ====="
find /opt/ai-defense-manager /var/backups /root \
  -maxdepth 3 -type d \
  \( -iname '*backup*' -o -iname '*ai-defense*' -o -iname '*fss*' \) \
  -printf '%TY-%Tm-%Td %TH:%TM %m %u:%g %p\n' 2>/dev/null \
  | head -60

echo
echo "===== DATABASE AND WAL FILES ====="
ls -lah /opt/ai-defense-manager/data/

echo
echo "===== BACKUP REFERENCES IN PROJECT ====="
grep -RniE 'backup|sqlite.*backup|VACUUM INTO|ai-defense\.db' \
  /opt/ai-defense-manager/scripts \
  /opt/ai-defense-manager/app \
  /etc/systemd/system 2>/dev/null \
  | head -80 || true

echo
echo "===== JOURNAL PERSISTENCE ====="
journalctl --disk-usage
ls -ld /var/log/journal 2>/dev/null || true
```

> **実行先：VM 230**

```bash
set -euo pipefail

echo "===== AI DEFENSE BACKUP FILES ====="
find /var/backups/ai-defense-manager \
     /root/ai-defense-manager-backups \
     /root/ai-defense-backup-20261121-012803 \
     /root/ai-defense-backup-privacy-sqlite-20261121 \
     -maxdepth 3 -type f \
     -printf '%TY-%Tm-%Td %TH:%TM:%TS %s bytes %m %u:%g %p\n' \
     2>/dev/null | sort -r | head -100

echo
echo "===== BACKUP DIRECTORY SIZES ====="
du -sh /var/backups/ai-defense-manager \
       /root/ai-defense-manager-backups \
       /root/ai-defense-backup-20261121-012803 \
       /root/ai-defense-backup-privacy-sqlite-20261121 \
       2>/dev/null || true

echo
echo "===== BACKUP SCRIPTS ====="
find /opt/ai-defense-manager /usr/local/sbin /usr/local/bin \
     -maxdepth 3 -type f \
     \( -iname '*backup*' -o -iname '*restore*' \) \
     -printf '%m %u:%g %p\n' 2>/dev/null | head -80

echo
echo "===== BACKUP RELATED SYSTEMD DEFINITIONS ====="
grep -RniE 'ai-defense-manager-backups|/var/backups/ai-defense-manager|sqlite.*backup|VACUUM INTO' \
     /etc/systemd/system /etc/cron.d /etc/cron.daily /etc/cron.weekly \
     /usr/local/sbin /usr/local/bin 2>/dev/null | head -100 || true

echo
echo "===== CURRENT DB METADATA ====="
stat -c 'PATH=%n SIZE=%s MODE=%a OWNER=%U:%G MTIME=%y' \
  /opt/ai-defense-manager/data/ai-defense.db
```

FSS の検証のタイマーは動いていますが、それは AI Defense Manager の SQLite の DB のバックアップとは別のものです。バックアップのスクリプトや専用のタイマーは見つからず、残っていた DB のバックアップは、どれも2026年11月27日04時39分以前のもの（90,112 bytes）でした。

> **実行先：VM 230**

```bash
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
```

| 項目 | 今の DB | 11月27日04:39 のバックアップ |
|---|---|---|
| 表の数 | 11 | 7 |
| 大きさ | 192,512 bytes | 90,112 bytes |
| `integrity_check` | `ok` | ― |

今の DB にある `dependency_monitor_history`・`dependency_monitor_state`・`execution_records`・`notification_outbox` は、前のバックアップにはありません。前のバックアップは今の DB の復旧には足りません。空きは約39 GB あります。DB は WAL のモードなので、ファイルをそのまま写すのではなく、SQLite のバックアップの API を使います。

# 第3章　バックアップを作る

## 3.1　スクリプトとサービス・タイマー

バックアップは一時的なファイルに作り、整合性の検証に通ったものだけを正式に保存します。最初のバックアップに成功してからタイマーを有効にします（スクリプトは `set -e` なので、最初のバックアップに失敗するとタイマーの有効化まで進みません）。

> **実行先：VM 230**

```bash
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
```

ユニットの検証は成功しましたが、最初のバックアップに失敗しました。

> **実行先：VM 230**

```bash
echo "===== SERVICE STATUS ====="
systemctl status ai-defense-db-backup.service --no-pager -l

echo
echo "===== SERVICE JOURNAL ====="
journalctl -u ai-defense-db-backup.service -n 50 --no-pager

echo
echo "===== SCRIPT METADATA ====="
stat -c '%A %a %U:%G %n' /usr/local/sbin/ai-defense-db-backup
head -8 /usr/local/sbin/ai-defense-db-backup

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /var/backups/ai-defense-manager/daily

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
```

## 3.2　権限を足す

サービスは root で動きますが、`CapabilityBoundingSet=` で root のファイルを読む権限まで削られていて、アクセス権 `750` の DB のディレクトリを通れませんでした。DB の破損ではありません。読むのに要る `CAP_DAC_READ_SEARCH` だけを許します。

> **実行先：VM 230**

```bash
set -euo pipefail

UNIT=/etc/systemd/system/ai-defense-db-backup.service

echo "===== APPLY MINIMAL READ CAPABILITY ====="
sed -i 's/^CapabilityBoundingSet=$/CapabilityBoundingSet=CAP_DAC_READ_SEARCH/' "$UNIT"

echo
echo "===== VALIDATE UNIT ====="
systemd-analyze verify "$UNIT"

echo
echo "===== RELOAD SYSTEMD ====="
systemctl daemon-reload

echo
echo "===== RUN INITIAL BACKUP ====="
systemctl reset-failed ai-defense-db-backup.service
systemctl start ai-defense-db-backup.service

echo
echo "===== SERVICE RESULT ====="
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-db-backup.service -n 15 --no-pager

echo
echo "===== BACKUP FILES ====="
find /var/backups/ai-defense-manager/daily -maxdepth 1 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM %s bytes %m %u:%g %f\n' | sort -r

echo
echo "===== TIMER REMAINS DISABLED ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
```

> **実行先：VM 230**

```bash
echo "===== SERVICE STATUS ====="
systemctl status ai-defense-db-backup.service --no-pager -l

echo
echo "===== LATEST SERVICE JOURNAL ====="
journalctl -u ai-defense-db-backup.service -n 30 --no-pager

echo
echo "===== EFFECTIVE SERVICE CONFIG ====="
systemctl cat ai-defense-db-backup.service

echo
echo "===== SYSTEMD SANDBOX PROPERTIES ====="
systemctl show ai-defense-db-backup.service \
  -p User -p Group -p CapabilityBoundingSet \
  -p AmbientCapabilities -p NoNewPrivileges \
  -p ProtectSystem -p ProtectHome \
  -p ReadOnlyPaths -p ReadWritePaths \
  -p InaccessiblePaths -p RestrictFileSystems \
  --no-pager

echo
echo "===== DATABASE DIRECTORY ACCESS ====="
namei -l /opt/ai-defense-manager/data/ai-defense.db
```

まだ失敗しました。SQLite は WAL のモードで、読み取り専用で開くときにも共有メモリのファイル（`-shm`）を作る必要がありますが、`ReadOnlyPaths` が DB のディレクトリへの書き込みを禁じていました。DB の本体は読み取り専用の接続のまま、サービスのディレクトリの制限だけを直します。

> **実行先：VM 230**

```bash
set -euo pipefail

UNIT=/etc/systemd/system/ai-defense-db-backup.service

echo "===== UPDATE SQLITE WAL ACCESS ====="
sed -i \
  -e '\|^ReadOnlyPaths=/opt/ai-defense-manager/data$|d' \
  "$UNIT"

grep -q '^ReadWritePaths=/opt/ai-defense-manager/data$' "$UNIT" || \
  sed -i '/^ReadWritePaths=\/var\/backups\/ai-defense-manager\/daily$/a ReadWritePaths=/opt/ai-defense-manager/data' "$UNIT"

echo
echo "===== VALIDATE AND RELOAD ====="
systemd-analyze verify "$UNIT"
systemctl daemon-reload

echo
echo "===== RUN BACKUP ====="
systemctl reset-failed ai-defense-db-backup.service
systemctl start ai-defense-db-backup.service

echo
echo "===== RESULT ====="
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-db-backup.service -n 15 --no-pager

echo
echo "===== BACKUP FILES ====="
find /var/backups/ai-defense-manager/daily -maxdepth 1 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM %s bytes %m %u:%g %f\n' | sort -r

echo
echo "===== TIMER STATE (MUST REMAIN DISABLED) ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
```

> **実行先：VM 230**

```bash
echo "===== LATEST BACKUP ERROR ====="
systemctl status ai-defense-db-backup.service --no-pager -l
journalctl -u ai-defense-db-backup.service -n 20 --no-pager

echo
echo "===== EFFECTIVE SERVICE SETTINGS ====="
systemctl cat ai-defense-db-backup.service
systemctl show ai-defense-db-backup.service \
  -p CapabilityBoundingSet -p ReadOnlyPaths -p ReadWritePaths \
  -p ProtectSystem -p ProtectHome -p PrivateTmp \
  -p RestrictFileSystems --no-pager

echo
echo "===== DATABASE DIRECTORY CONTENTS ====="
ls -lah /opt/ai-defense-manager/data/
stat -c '%A %a %U:%G %n' /opt/ai-defense-manager/data

echo
echo "===== BACKUP DIRECTORY CONTENTS ====="
ls -lah /var/backups/ai-defense-manager/daily/

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
```

まだ失敗しました。サービスは `CAP_DAC_READ_SEARCH` しか持たず、DB のディレクトリの持ち主でもないため、共有メモリの操作を終えられません。`CAP_DAC_OVERRIDE` も足します。`ProtectSystem=strict` と `ReadWritePaths` によるアクセスの範囲の制限は保ち、DB の本体は引き続き `mode=ro` で開きます。

> **実行先：VM 230**

```bash
set -euo pipefail

UNIT=/etc/systemd/system/ai-defense-db-backup.service

echo "===== UPDATE CAPABILITY BOUNDING SET ====="
sed -i \
  's/^CapabilityBoundingSet=.*/CapabilityBoundingSet=CAP_DAC_READ_SEARCH CAP_DAC_OVERRIDE/' \
  "$UNIT"

echo
echo "===== VALIDATE UNIT ====="
systemd-analyze verify "$UNIT"

echo
echo "===== RELOAD SYSTEMD ====="
systemctl daemon-reload

echo
echo "===== RUN INITIAL BACKUP ====="
systemctl reset-failed ai-defense-db-backup.service
systemctl start ai-defense-db-backup.service

echo
echo "===== SERVICE RESULT ====="
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-db-backup.service -n 15 --no-pager

echo
echo "===== DATABASE DIRECTORY AFTER RUN ====="
ls -lah /opt/ai-defense-manager/data/

echo
echo "===== BACKUP DIRECTORY ====="
ls -lah /var/backups/ai-defense-manager/daily/

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-db-backup.timer 2>&1 || true
systemctl is-active ai-defense-db-backup.timer 2>&1 || true
```

最初のバックアップ `ai-defense-20261127T201901Z.db`（192,512 bytes）ができ、スクリプトの整合性の検証と必須の表の確認に通りました。

## 3.3　WAL・SHM のファイルの持ち主

> **実行先：VM 230**

```bash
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
```

バックアップは `integrity_check=ok`、11の表、必須の4つの表がすべてありました。ただし、バックアップのときに DB のディレクトリに root の持ち物の `ai-defense.db-shm` と `ai-defense.db-wal` ができていて、特に SHM は `root:root 600` でした。サービスのユーザー `ai-defense` が使えなくなるおそれがあります。

> **実行先：VM 230**

```bash
echo "===== ACL TOOL ====="
command -v setfacl || true
command -v getfacl || true

echo
echo "===== BACKUP DIRECTORY ACL ====="
getfacl -p /var/backups/ai-defense-manager/daily 2>/dev/null || true

echo
echo "===== SERVICE USER ====="
id ai-defense

echo
echo "===== CURRENT DB FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %n' /opt/ai-defense-manager/data/ai-defense.db*
```

ACL の道具（`setfacl`・`getfacl`）は入っていませんでした。パッケージは足さず、バックアップの保存先の `root:root`・`700` も保ったまま、SQLite の接続を閉じたあとに WAL・SHM の持ち主を `ai-defense` に戻す処理を足します。

> **実行先：VM 230**

```bash
echo "===== BACKUP SCRIPT ====="
sed -n '1,240p' /usr/local/sbin/ai-defense-db-backup

echo
echo "===== EFFECTIVE SERVICE SETTINGS ====="
systemctl cat ai-defense-db-backup.service

echo
echo "===== BACKUP TIMER UNIT ====="
systemctl cat ai-defense-db-backup.timer

echo
echo "===== DATABASE SIDE FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %s %n' /opt/ai-defense-manager/data/ai-defense.db*
```

> **実行先：VM 230**

```bash
set -e
cd /opt/ai-defense-manager

echo "===== PATCH BACKUP SCRIPT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("/usr/local/sbin/ai-defense-db-backup")
s = p.read_text()

needle = """            source.close()
            source = None

            os.chmod(temp_path, 0o600)
"""
replacement = """            source.close()
            source = None

            # Restore SQLite sidecar ownership after this backup connection closes.
            import pwd
            import grp
            db_uid = pwd.getpwnam('ai-defense').pw_uid
            db_gid = grp.getgrnam('ai-defense').gr_gid
            for sidecar in (
                Path(str(SOURCE) + '-wal'),
                Path(str(SOURCE) + '-shm'),
            ):
                if sidecar.exists():
                    os.chown(sidecar, db_uid, db_gid)

            os.chmod(temp_path, 0o600)
"""

if needle not in s:
    raise SystemExit("PATCH_ABORTED: expected source-close block not found")
if "Restore SQLite sidecar ownership" in s:
    raise SystemExit("PATCH_ABORTED: patch already present")

p.write_text(s.replace(needle, replacement, 1))
PY

echo
echo "===== RESTORE EXISTING SIDECAR OWNERSHIP ====="
chown ai-defense:ai-defense \
  /opt/ai-defense-manager/data/ai-defense.db-shm \
  /opt/ai-defense-manager/data/ai-defense.db-wal

echo
echo "===== VERIFY SCRIPT AND OWNERSHIP ====="
grep -A15 -B3 "Restore SQLite sidecar ownership" \
  /usr/local/sbin/ai-defense-db-backup
stat -c '%A %a %U:%G %s %n' \
  /opt/ai-defense-manager/data/ai-defense.db*
```

> **実行先：VM 230**

```bash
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
```

DB の本体・WAL・SHM の3つのファイルは `ai-defense:ai-defense`・`600` に戻りましたが、直したスクリプトでのバックアップは失敗しました。

```text
PermissionError: [Errno 1] Operation not permitted:
'/opt/ai-defense-manager/data/ai-defense.db-wal'
```

systemd の `CapabilityBoundingSet` に `CAP_CHOWN` が無いため、持ち主を戻せませんでした。`CAP_CHOWN` だけを足します。

> **実行先：VM 230**

```bash
set -e

UNIT=/etc/systemd/system/ai-defense-db-backup.service

echo "===== ADD CAP_CHOWN ====="
sed -i \
  's/^CapabilityBoundingSet=.*/CapabilityBoundingSet=CAP_DAC_READ_SEARCH CAP_DAC_OVERRIDE CAP_CHOWN/' \
  "$UNIT"

echo
echo "===== VALIDATE AND RELOAD ====="
systemd-analyze verify "$UNIT"
systemctl daemon-reload
systemctl show ai-defense-db-backup.service \
  -p CapabilityBoundingSet --no-pager

echo
echo "===== RUN BACKUP ====="
systemctl start ai-defense-db-backup.service
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus --no-pager

echo
echo "===== RECENT BACKUP LOG ====="
journalctl -u ai-defense-db-backup.service -n 8 --no-pager

echo
echo "===== DATABASE FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %s %n' /opt/ai-defense-manager/data/ai-defense.db*
```

バックアップは成功し（192,512 bytes）、DB の本体・WAL・SHM はすべて `ai-defense:ai-defense`・`600`、保存先は `root:root`・`700` のままでした。

## 3.4　確かめてからタイマーを有効にする

> **実行先：VM 230**

```bash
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
```

| 項目 | 結果 |
|---|---|
| 最初のバックアップ | `ai-defense-20261127T202430Z.db`（192,512 bytes） |
| 整合性 | `integrity_check=ok`、11の表、必須の表がすべてある |
| 権限 | 保存先 `root:root`・`700`、ファイル `root:root`・`600` |
| タイマー | `enabled`・`active`、毎日 02:15（日本時間） |

# おわりに

第93部で、AI Defense Manager の DB の日次のバックアップを作りました。

| 項目 | 結果 |
|---|---|
| 通知の運用 | ワーカーは正常、失敗・Dead Letter は0件 |
| 方式 | SQLite のオンラインのバックアップ、検証に通ったものだけを保存 |
| 権限 | `CAP_DAC_READ_SEARCH`・`CAP_DAC_OVERRIDE`・`CAP_CHOWN` だけを許可 |
| WAL・SHM | バックアップのあとに持ち主を `ai-defense` に戻す |
| タイマー | 毎日 02:15、14日分を残す |

次の第94部では、5番目のエージェント「SecurityReportAgent」を作ります。
