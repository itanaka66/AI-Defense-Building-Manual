---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第92部　通知のワーカーを本番で動かす"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第92部です。第91部で、5分ごとの見張りから通知の Outbox に登録するようにしました。ここでは、通知のワーカーを確かめてから本番で動かします。

1. SMTP が無効のまま、ワーカーを手で1回動かす
2. 一時的な DB で、CLI を通した正常の流れ・送信の失敗と Dead Letter・リースの期限切れを確かめる
3. SMTP を有効にし、ワーカーの systemd のサービスとタイマー（1分ごと）を作る
4. 障害と回復のメールを実際に1通ずつ送り、届いたことを確かめてからタイマーを動かす

既存の5分ごとの見張り（Dependency Monitor）は変えません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　SMTP が無効のままワーカーを動かす

`ai-defense` のユーザーで、`/etc/ai-defense-manager/smtp.env` をワーカーのプロセスだけに読ませて、1回だけ動かします。`AIDM_SMTP_ENABLED=false` のままなので、メールは送らず、Outbox も更新しません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP CONFIG FILE PERMISSION ====="
stat -c 'owner=%U group=%G mode=%a' /etc/ai-defense-manager/smtp.env
runuser -u ai-defense -- test -r /etc/ai-defense-manager/smtp.env \
  && echo "SMTP_ENV_READABLE=YES" \
  || { echo "SMTP_ENV_READABLE=NO"; exit 1; }

echo
echo "===== SMTP DISABLED WORKER TEST ====="
runuser -u ai-defense -- /bin/bash -c '
  set -a
  . /etc/ai-defense-manager/smtp.env
  set +a

  if [ "$AIDM_SMTP_ENABLED" != "false" ]; then
    echo "SAFETY_ABORT: SMTP is not disabled"
    exit 20
  fi

  exec /opt/ai-defense-manager/venv/bin/python \
    -m app.cli.notification_worker \
    --db-path /opt/ai-defense-manager/data/ai-defense.db \
    --limit 1
'
echo "WORKER_EXIT_CODE=$?"
```

SMTP の設定のファイルを読め、SMTP は `false`、ワーカーは終了の状態 `0` で `disabled` を返しました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WORKER CLI OPTIONS ====="
sed -n '1,220p' app/cli/notification_worker.py

echo
echo "===== WORKER SERVICE API ====="
sed -n '1,260p' app/services/notification_worker.py

echo
echo "===== OUTBOX TEST FILES ====="
find tests -maxdepth 1 -type f \
  \( -name '*notification*' -o -name '*outbox*' \) \
  -printf '%f\n' | sort

echo
echo "===== WORKER INTEGRATION TEST REFERENCES ====="
grep -R -n -E 'process_notifications|run_worker|send_notification|claim_due_notifications' \
  tests/test_notification* tests/test_outbox* 2>/dev/null | head -60
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WORKER TESTS ====="
sed -n '1,240p' tests/test_notification_worker.py

echo
echo "===== OUTBOX INTEGRATION TESTS ====="
sed -n '1,260p' tests/test_notification_outbox_integration.py

echo
echo "===== OUTBOX API ====="
sed -n '1,300p' app/services/notification_outbox.py

echo
echo "===== CLI OPTIONS ====="
sed -n '1,180p' app/cli/notification_worker.py
```

`smtp_enabled=False` のときは、DB を開く前に `disabled` を返す作りです。送信に成功したら `mark_notification_sent()`、失敗したら `mark_notification_failed()` を呼びます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker \
  tests.test_notification_outbox \
  tests.test_notification_outbox_integration \
  -v
```

ワーカー・Outbox・障害の検知の連携のテスト15件が合格しました。

# 第2章　一時的な DB で確かめる

## 2.1　正常の流れ

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP ENV SAFETY ====="
if grep -Eq '^AIDM_SMTP_ENABLED=false$' /etc/ai-defense-manager/smtp.env; then
  echo "SMTP_DISABLED_IN_ENV=YES"
else
  echo "SMTP_DISABLED_IN_ENV=NO"
fi

echo
echo "===== WORKER FILE PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager/venv/bin/python \
  /opt/ai-defense-manager/app/cli/notification_worker.py \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== TEST RUNNER VERSION ====="
/opt/ai-defense-manager/venv/bin/python --version

echo
echo "===== WORKER UNIT/TIMER EXISTENCE ====="
systemctl list-unit-files --no-legend \
  'ai-defense-notification-worker*' 2>/dev/null || true
```

SMTP は無効、本番の DB は `ai-defense:ai-defense` の `600`、ワーカーの systemd のサービスとタイマーはまだありません。`/tmp` に一時的な DB を作り、送る関数をテスト用に差し替えて、CLI そのものを動かします。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import json
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
)
from app.services.notification_worker import run_notification_worker

with tempfile.TemporaryDirectory(prefix="aidm-worker-e2e-") as tmp:
    db = Path(tmp) / "e2e.db"
    initialize_notification_outbox(db)

    event_time = (
        datetime.now(timezone.utc) - timedelta(minutes=1)
    ).isoformat()

    with sqlite3.connect(db) as conn:
        inserted = enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            event_time,
        )
        print("EVENT_INSERTED:", inserted)
        print("EVENT_TIME_UTC:", event_time)

    with patch("app.services.notification_worker.settings") as cfg:
        cfg.smtp_enabled = True
        cfg.smtp_host = "mock.invalid"
        cfg.smtp_port = 587
        cfg.smtp_from = "test@example.invalid"
        cfg.smtp_to = "test@example.invalid"
        cfg.smtp_username = None
        cfg.smtp_password = None
        cfg.smtp_timeout_seconds = 1
        cfg.smtp_tls_server_name = None

        with patch(
            "app.services.notification_worker.send_notification"
        ) as mock_send:
            result = run_notification_worker(db, limit=1)
            print("WORKER_RESULT:", json.dumps(result, ensure_ascii=False))
            print("MOCK_SEND_CALLS:", mock_send.call_count)

    with sqlite3.connect(db) as conn:
        row = conn.execute("""
            SELECT status, attempts, lease_token, last_error
            FROM notification_outbox
        """).fetchone()
        print("OUTBOX_ROW:", row)
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

    assert inserted is True
    assert result == {
        "status": "ok",
        "claimed": 1,
        "sent": 1,
        "failed": 0,
        "unconfirmed": 0,
    }
    assert mock_send.call_count == 1
    assert row == ("sent", 1, None, None)

print("E2E_RESULT: PASS")
PY
```

| 確かめた項目 | 結果 |
|---|---|
| 障害のイベントの登録 | 成功 |
| ワーカーの取り出し | 1件 |
| 送る関数（差し替え）の呼び出し | 1回 |
| Outbox の状態 | `sent`（`attempts` 1、`last_error` NULL） |
| リースのトークン | 外れた |
| SQLite の整合性 | `ok` |

## 2.2　送信の失敗と Dead Letter

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
)
from app.services.notification_worker import run_notification_worker

def now():
    return datetime.now(timezone.utc).isoformat()

with tempfile.TemporaryDirectory(prefix="aidm-worker-failure-") as tmp:
    db = Path(tmp) / "failure.db"
    initialize_notification_outbox(db)

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            (datetime.now(timezone.utc) - timedelta(minutes=2)).isoformat(),
        )

    with patch("app.services.notification_worker.settings") as cfg:
        cfg.smtp_enabled = True
        cfg.smtp_host = "mock.invalid"
        cfg.smtp_port = 587
        cfg.smtp_from = "test@example.invalid"
        cfg.smtp_to = "test@example.invalid"
        cfg.smtp_username = None
        cfg.smtp_password = None
        cfg.smtp_timeout_seconds = 1
        cfg.smtp_tls_server_name = None

        with patch(
            "app.services.notification_worker.send_notification",
            side_effect=RuntimeError("sensitive SMTP response"),
        ) as mock_send:
            for attempt in range(1, 6):
                result = run_notification_worker(db, limit=1)

                with sqlite3.connect(db) as conn:
                    row = conn.execute("""
                        SELECT status, attempts, lease_token, last_error
                        FROM notification_outbox
                    """).fetchone()

                print(
                    f"ATTEMPT_{attempt}:",
                    result,
                    "ROW=", row,
                )

                assert result["failed"] == 1
                assert row[1] == attempt
                assert row[2] is None
                assert row[3] == "smtp_runtimeerror"
                assert "sensitive" not in row[3]

                if attempt < 5:
                    assert row[0] == "pending"
                    # 次の再試行を可能にするため一時DB内だけ時刻を進める
                    with sqlite3.connect(db) as conn:
                        conn.execute("""
                            UPDATE notification_outbox
                            SET available_at = ?
                        """, (
                            (datetime.now(timezone.utc)
                             - timedelta(seconds=1)).isoformat(),
                        ))
                else:
                    assert row[0] == "dead_letter"

            print("MOCK_SEND_CALLS:", mock_send.call_count)
            assert mock_send.call_count == 5

    with sqlite3.connect(db) as conn:
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

print("FAILURE_E2E_RESULT: PASS")
PY
```

| 回 | 結果 | Outbox の状態 |
|---:|---|---|
| 1〜4 | 失敗 | `pending` |
| 5 | 失敗 | `dead_letter` |

`attempts=5` で、リースのトークンは毎回外れ、エラーの記録は `smtp_runtimeerror` だけでした。SMTP の応答の本文などの秘密の情報は記録されていません。

## 2.3　リースの期限切れ

ワーカーが処理の途中で止まった場合を想定し、リースの期限が切れたあとに別のワーカーが取り直せるかを確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

from app.services.notification_outbox import (
    enqueue_dependency_transition,
    initialize_notification_outbox,
    claim_due_notifications,
    mark_notification_sent,
)

def ts(delta=0):
    return (
        datetime.now(timezone.utc) + timedelta(seconds=delta)
    ).isoformat()

with tempfile.TemporaryDirectory(prefix="aidm-lease-e2e-") as tmp:
    db = Path(tmp) / "lease.db"
    initialize_notification_outbox(db)

    with sqlite3.connect(db) as conn:
        enqueue_dependency_transition(
            conn,
            {"dependency": "ollama", "from": "up", "to": "down"},
            ts(-120),
        )

    # Worker Aがイベントを取得
    first = claim_due_notifications(
        db, ts(), limit=1, lease_seconds=2
    )
    assert len(first) == 1
    token_a = first[0]["lease_token"]
    print("WORKER_A_CLAIMED:", first[0]["id"])
    print("WORKER_A_TOKEN_PRESENT:", bool(token_a))

    # Lease期限前はWorker Bが取得できない
    before_expiry = claim_due_notifications(
        db, ts(1), limit=1, lease_seconds=2
    )
    print("BEFORE_EXPIRY_RECLAIM:", len(before_expiry))
    assert before_expiry == []

    # 時刻を進めてLease期限切れを再現
    reclaimed = claim_due_notifications(
        db, ts(3), limit=1, lease_seconds=120
    )
    assert len(reclaimed) == 1
    token_b = reclaimed[0]["lease_token"]
    print("WORKER_B_RECLAIMED:", reclaimed[0]["id"])
    print("TOKEN_CHANGED:", token_a != token_b)
    assert token_a != token_b

    # 古いWorker Aは更新できない
    stale_update = mark_notification_sent(
        db, reclaimed[0]["id"], token_a, ts()
    )
    print("STALE_WORKER_UPDATE:", stale_update)
    assert stale_update is False

    # 新しいWorker Bは正常に確定できる
    valid_update = mark_notification_sent(
        db, reclaimed[0]["id"], token_b, ts()
    )
    print("CURRENT_WORKER_UPDATE:", valid_update)
    assert valid_update is True

    with sqlite3.connect(db) as conn:
        row = conn.execute("""
            SELECT status, attempts, lease_token, sent_at
            FROM notification_outbox
        """).fetchone()
        print("FINAL_ROW:", row)
        print("INTEGRITY:", conn.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0])

    assert row[0] == "sent"
    assert row[1] == 2
    assert row[2] is None
    assert row[3] is not None

print("LEASE_E2E_RESULT: PASS")
PY
```

| 確かめた項目 | 結果 |
|---|---|
| ワーカー A の取り出し | 成功 |
| 期限の前のワーカー B の取り直し | 拒否 |
| 期限切れのあとのワーカー B の取り直し | 成功（トークンが変わる） |
| 古いトークンでの「送った」の更新 | `False`（拒否） |
| 新しいトークンでの「送った」の更新 | `True` |
| 最後の状態 | `sent`、`attempts=2` |

## 2.4　本番の確認と全体のテスト

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP ENABLE FLAG ====="
grep -E '^AIDM_SMTP_ENABLED=' /etc/ai-defense-manager/smtp.env \
  | sed 's/=.*/=<value hidden>/'

echo
echo "===== NOTIFICATION WORKER UNITS ====="
for unit in \
  ai-defense-notification-worker.service \
  ai-defense-notification-worker.timer
do
  if systemctl list-unit-files --no-legend "$unit" 2>/dev/null \
      | grep -q "$unit"; then
    systemctl is-enabled "$unit" 2>/dev/null || true
    systemctl is-active "$unit" 2>/dev/null || true
  else
    echo "$unit: NOT_INSTALLED"
  fi
done

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager

echo
echo "===== PRODUCTION DATABASE READ-ONLY CHECK ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{db}?mode=ro"

with sqlite3.connect(uri, uri=True) as conn:
    print("DB_EXISTS:", db.is_file())
    print("DB_SIZE_BYTES:", db.stat().st_size)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])

    tables = {
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table'"
        )
    }
    print("TABLE_notification_outbox:",
          "PRESENT" if "notification_outbox" in tables else "ABSENT")

    if "notification_outbox" in tables:
        rows = conn.execute("""
            SELECT status, COUNT(*)
            FROM notification_outbox
            GROUP BY status
            ORDER BY status
        """).fetchall()
        print("OUTBOX_STATUS_COUNTS:", rows)
PY
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP ENABLED VALUE ====="
 /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

env = Path("/etc/ai-defense-manager/smtp.env")
value = None
for line in env.read_text().splitlines():
    if line.startswith("AIDM_SMTP_ENABLED="):
        value = line.split("=", 1)[1].strip().lower()
        break

print("SMTP_ENABLED:", value if value in ("true", "false") else "UNSET_OR_INVALID")
PY

echo
echo "===== FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v 2>&1
TEST_RC=${PIPESTATUS[0]}
echo
echo "FULL_TEST_EXIT_CODE=$TEST_RC"
exit "$TEST_RC"
```

ワーカーのサービスとタイマーはまだ無く、見張りのタイマーは `enabled / active`、Outbox の表はあって0件、SQLite の整合性は `ok` でした。全258件が合格しました。

# 第3章　本番で動かす

## 3.1　最後の確認

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SMTP CONFIGURATION (SAFE) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path
p = Path("/etc/ai-defense-manager/smtp.env")
keys = (
    "AIDM_SMTP_ENABLED",
    "AIDM_SMTP_HOST",
    "AIDM_SMTP_PORT",
    "AIDM_SMTP_USERNAME",
    "AIDM_SMTP_FROM",
    "AIDM_SMTP_TO",
    "AIDM_SMTP_TIMEOUT_SECONDS",
    "AIDM_SMTP_TLS_SERVER_NAME",
)
values = {}
for line in p.read_text().splitlines():
    if "=" in line and not line.lstrip().startswith("#"):
        k, v = line.split("=", 1)
        values[k.strip()] = v.strip()

for key in keys:
    value = values.get(key, "<unset>")
    if key == "AIDM_SMTP_USERNAME" and value != "<unset>":
        value = "<configured>"
    print(f"{key}={value}")

print("PASSWORD_PRESENT:", bool(values.get("AIDM_SMTP_PASSWORD")))
print("ENV_FILE_MODE:", oct(p.stat().st_mode & 0o777))
print("ENV_FILE_OWNER_UID:", p.stat().st_uid)
print("ENV_FILE_OWNER_GID:", p.stat().st_gid)
PY

echo
echo "===== WORKER CLI HELP ====="
/opt/ai-defense-manager/venv/bin/python -m app.cli.notification_worker --help

echo
echo "===== EXISTING SYSTEMD UNITS ====="
systemctl cat ai-defense-dependency-monitor.service
systemctl cat ai-defense-dependency-monitor.timer

echo
echo "===== WORKER FILES ====="
ls -l app/cli/notification_worker.py app/services/notification_worker.py
namei -l /etc/ai-defense-manager/smtp.env
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== WORKER UNIT COLLISIONS ====="
for unit in ai-defense-notification-worker.service ai-defense-notification-worker.timer; do
    if systemctl list-unit-files --no-legend "$unit" | grep -q "$unit"; then
        echo "$unit: EXISTS"
    else
        echo "$unit: ABSENT"
    fi
done
```

SMTP の認証情報は設定済みで、`ai-defense` のユーザーから環境ファイルを読めます。

## 3.2　SMTP を有効にし、サービスとタイマーを作る

SMTP を有効にし、専用の systemd のサービス（oneshot）とタイマー（1分ごと）を作ります。テストの前にたまっていた通知が思いがけず送られないよう、**タイマーは登録と有効化までにして、まだ起動しません**。

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="/root/aidm-notification-activation-${STAMP}"
mkdir -m 700 "$BACKUP"

echo "===== BACKUP SMTP CONFIG ====="
cp -a /etc/ai-defense-manager/smtp.env "$BACKUP/smtp.env"

echo "===== ENABLE SMTP ====="
sed -i 's/^AIDM_SMTP_ENABLED=.*/AIDM_SMTP_ENABLED=true/' \
  /etc/ai-defense-manager/smtp.env
grep '^AIDM_SMTP_ENABLED=' /etc/ai-defense-manager/smtp.env

echo "===== CREATE WORKER SERVICE ====="
cat > /etc/systemd/system/ai-defense-notification-worker.service <<'EOF'
[Unit]
Description=AI Defense Notification Outbox Worker
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=ai-defense
Group=ai-defense
WorkingDirectory=/opt/ai-defense-manager
EnvironmentFile=/etc/ai-defense-manager/smtp.env
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.notification_worker --db-path /opt/ai-defense-manager/data/ai-defense.db --limit 10
TimeoutStartSec=120s
UMask=0077

NoNewPrivileges=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectSystem=strict
ProtectHome=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
RestrictSUIDSGID=yes
CapabilityBoundingSet=
ReadWritePaths=/opt/ai-defense-manager/data
EOF

echo "===== CREATE WORKER TIMER ====="
cat > /etc/systemd/system/ai-defense-notification-worker.timer <<'EOF'
[Unit]
Description=Run AI Defense Notification Worker Every Minute

[Timer]
OnBootSec=2min
OnUnitActiveSec=1min
AccuracySec=15s
Unit=ai-defense-notification-worker.service

[Install]
WantedBy=timers.target
EOF

echo "===== SYSTEMD RELOAD AND VERIFY ====="
systemctl daemon-reload
systemd-analyze verify \
  /etc/systemd/system/ai-defense-notification-worker.service \
  /etc/systemd/system/ai-defense-notification-worker.timer

echo "===== ENABLE TIMER WITHOUT STARTING ====="
systemctl enable ai-defense-notification-worker.timer

echo "===== CURRENT OUTBOX PREFLIGHT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status
        ORDER BY status
    """).fetchall()
    print("OUTBOX_STATUS_COUNTS:", rows)
    print("PENDING_OR_SENDING:",
          sum(count for status, count in rows
              if status in ("pending", "sending")))
PY

echo "===== TIMER STATE (MUST NOT BE ACTIVE YET) ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer || true

echo "===== UNIT STATUS ====="
systemctl show ai-defense-notification-worker.service \
  -p User -p Group -p EnvironmentFiles -p ExecStart --no-pager

echo "BACKUP_DIR=$BACKUP"
echo "CONFIGURATION_STAGE: COMPLETE"
```

SMTP は有効、ワーカーのサービスは登録済み、タイマーは `enabled / inactive` です。送る予定のイベントは0件でした。

## 3.3　障害のメールを送る

本番の Outbox にテスト用の「Ollama の障害」のイベントを1件だけ登録し、systemd を通してワーカーを1回動かします。宛先は設定済みの `test@gmail.com` です。

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== INSERT ONE TEST INCIDENT EVENT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from datetime import datetime, timezone
from app.services.notification_outbox import enqueue_dependency_transition

db = "/opt/ai-defense-manager/data/ai-defense.db"
occurred_at = datetime.now(timezone.utc).isoformat()

with sqlite3.connect(db) as conn:
    enqueue_dependency_transition(
        conn,
        {"dependency": "ollama", "from": "up", "to": "down"},
        occurred_at,
    )

with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts
        FROM notification_outbox
        WHERE occurred_at = ?
    """, (occurred_at,)).fetchall()
    print("INSERTED_TEST_EVENTS:", rows)
    assert len(rows) == 1
    assert rows[0][3] == "pending"
PY

echo
echo "===== RUN ONE-SHOT WORKER VIA SYSTEMD ====="
systemctl start ai-defense-notification-worker.service

echo
echo "===== WORKER RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-notification-worker.service \
  --since "2 minutes ago" --no-pager -o cat

echo
echo "===== OUTBOX FINAL STATE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, status, attempts, lease_token, sent_at, last_error
        FROM notification_outbox
        ORDER BY id DESC LIMIT 3
    """).fetchall()
    for row in rows:
        print("OUTBOX_ROW:", row)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY

echo
echo "===== TIMER STILL NOT RUNNING ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer || true
```

ワーカーは `success` で、1件を取り出して送り、Outbox は `sent`、リースのトークンは外れ、SQLite の整合性は `ok` でした。構築時は、件名 `[AI Defense Manager] 障害発生: ollama` のメールが届き、本文に `ollama` の `up → down` が書かれていることを確かめました。

## 3.4　回復のメールを送る

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== INSERT RECOVERY TEST EVENT ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from datetime import datetime, timezone
from app.services.notification_outbox import enqueue_dependency_transition

db = "/opt/ai-defense-manager/data/ai-defense.db"
occurred_at = datetime.now(timezone.utc).isoformat()

with sqlite3.connect(db) as conn:
    enqueue_dependency_transition(
        conn,
        {"dependency": "ollama", "from": "down", "to": "up"},
        occurred_at,
    )

with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts
        FROM notification_outbox
        WHERE occurred_at = ?
    """, (occurred_at,)).fetchall()
    print("INSERTED_RECOVERY_EVENTS:", rows)
    assert len(rows) == 1 and rows[0][3] == "pending"
PY

echo
echo "===== RUN WORKER ONCE ====="
systemctl start ai-defense-notification-worker.service

echo
echo "===== WORKER RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp \
  -p ExecMainExitTimestamp --no-pager
journalctl -u ai-defense-notification-worker.service \
  --since "2 minutes ago" --no-pager -o cat

echo
echo "===== OUTBOX STATE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT id, event_type, dependency, status, attempts,
               lease_token, sent_at, last_error
        FROM notification_outbox
        ORDER BY id DESC LIMIT 3
    """).fetchall()
    for row in rows:
        print("OUTBOX_ROW:", row)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY

echo
echo "===== TIMER STATE ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer || true
```

| 項目 | 障害の通知 | 回復の通知 |
|---|---|---|
| イベント | `up → down` | `down → up` |
| Outbox の ID | 1 | 2 |
| SMTP の送信 | 成功 | 成功 |
| 試した回数 | 1回 | 1回 |
| 最後の状態 | `sent` | `sent` |

構築時は、回復のメールも届いたことを確かめました。

## 3.5　タイマーを動かす

> **実行先：VM 230**

```bash
set -euo pipefail

echo "===== START NOTIFICATION WORKER TIMER ====="
systemctl start ai-defense-notification-worker.timer

echo
echo "===== ENABLED / ACTIVE ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer

echo
echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all ai-defense-notification-worker.timer --no-pager

echo
echo "===== WORKER UNIT STATUS ====="
systemctl status ai-defense-notification-worker.service --no-pager -l | head -25

echo
echo "===== DEPENDENCY MONITOR PRESERVED ====="
systemctl is-enabled ai-defense-dependency-monitor.timer
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    rows = conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """).fetchall()
    print("OUTBOX_STATUS_COUNTS:", rows)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY
```

> **実行先：VM 230**

```bash
echo "===== WORKER SERVICE RESULT ====="
systemctl show ai-defense-notification-worker.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus \
  -p ExecMainStartTimestamp -p ExecMainExitTimestamp --no-pager

echo
echo "===== RECENT WORKER LOG ====="
journalctl -u ai-defense-notification-worker.service \
  -n 20 --no-pager -o short-iso

echo
echo "===== TIMER STATUS ====="
systemctl is-enabled ai-defense-notification-worker.timer
systemctl is-active ai-defense-notification-worker.timer
systemctl list-timers ai-defense-notification-worker.timer --no-pager

echo
echo "===== DEPENDENCY MONITOR TIMER ====="
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== OUTBOX STATUS ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
with sqlite3.connect(f"file:{db}?mode=ro", uri=True) as conn:
    print("OUTBOX_STATUS_COUNTS:", conn.execute("""
        SELECT status, COUNT(*)
        FROM notification_outbox
        GROUP BY status ORDER BY status
    """).fetchall())
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
PY
```

確かめたとき、ワーカーはまだ `activating`（oneshot のサービスが処理中）だったので、終わってから結果を確かめました。最初の定期の実行の結果は次のとおりで、送るものが無かったためです。

```text
{"status":"ok","claimed":0,"sent":0,"failed":0,"unconfirmed":0}
```

| 項目 | 状態 |
|---|---|
| SMTP | 有効 |
| ワーカーのサービス | 正常に終了（終了の状態 `0`） |
| ワーカーのタイマー | `enabled / active`、1分ごと |
| 送る予定のイベント | 0件 |
| 送ったイベント | 2件 |
| 見張りのタイマー | `active` |

# おわりに

第92部で、通知のワーカーを本番で動かしました。

| 部分 | 動き |
|---|---|
| 見張り（Dependency Monitor） | 5分ごとに依存するサービスを見張る |
| Outbox | 障害・回復のイベントを残す |
| 通知のワーカー | 1分ごとに送っていないイベントを処理する |
| SMTP | Postfix を通して上流の中継へ送る |
| 失敗のとき | やり直し、最大5回で Dead Letter |
| リース | ワーカーが止まったら取り直し、古いワーカーの更新は拒否 |

次の第93部では、運用の確認として通知のワーカーと Outbox を調べ、AI Defense Manager の DB のバックアップを作ります。
