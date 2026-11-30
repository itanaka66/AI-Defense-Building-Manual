---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第96部　シャドウの環境を作る"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第96部です。第95部で、動いている API（PID 724）がディスクの新しいコードを使っていないことを確かめました。ここでは、本番を止めずに新しいコードを確かめるため、本番から切り離した検証の環境（シャドウの環境）を作ります。

| 項目 | 本番 | シャドウ |
|---|---|---|
| 待ち受け | `127.0.0.1:8000` | `127.0.0.1:8001`（外に公開しない） |
| ソース | `/opt/ai-defense-manager` | `/var/tmp/ai-defense-manager-shadow/app` などのコピー |
| DB | `/opt/ai-defense-manager/data/ai-defense.db` | `/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db`（バックアップのコピー） |
| 実行のユーザー | `ai-defense` | `ai-defense` |
| 外への接続 | Ollama・Wazuh Relay・SMTP | どれも無効（つなげない先にする） |

本番のプロセス・8000番・systemd の設定・タイマーには触れません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　切り離すための調べ

## 1.1　待ち受けと DB の場所

> **実行先：VM 230**

```bash
echo "===== LISTENING TCP PORTS ====="
ss -ltnp

echo
echo "===== API SERVICE UNIT LOCATION ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p MainPID -p ExecMainStartTimestamp \
  -p FragmentPath -p DropInPaths

echo
echo "===== REVERSE PROXY REFERENCES TO PORT 8000 ====="
for d in /etc/nginx /etc/caddy /etc/haproxy; do
  if [ -d "$d" ]; then
    grep -RInE '127\.0\.0\.1:8000|localhost:8000|:8000' "$d" \
      --include='*.conf' --include='Caddyfile' 2>/dev/null || true
  fi
done

echo
echo "===== SYSTEMD REFERENCES TO PORT 8000 ====="
grep -RInE '127\.0\.0\.1:8000|localhost:8000|--port 8000' \
  /etc/systemd/system \
  --include='*.service' --include='*.conf' 2>/dev/null || true
```

今の API は `127.0.0.1:8000` だけで待ち受け、Nginx・Caddy・HAProxy の設定に 8000番への転送はありませんでした。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DATABASE PATH CONFIGURATION ====="
grep -RInE 'DATABASE|DB_PATH|SQLITE|database_path|ai-defense\.db' \
  app config \
  --include='*.py' --include='*.yaml' --include='*.yml' \
  --include='*.toml' 2>/dev/null | head -80

echo
echo "===== APPLICATION LIFESPAN ====="
sed -n '1,180p' app/main.py

echo
echo "===== DATABASE INITIALIZATION ====="
grep -nE 'def initialize_database|def get_connection|DB_PATH|DATABASE_PATH|sqlite3.connect|def _' \
  app/services/analysis_history.py | head -100

echo
echo "===== SERVICE ENVIRONMENT FILE REFERENCES ====="
systemctl show ai-defense-manager.service -p EnvironmentFiles
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== ANALYSIS HISTORY DB CONNECTION ====="
sed -n '1,180p' app/services/analysis_history.py

echo
echo "===== API TOKEN STORE ====="
sed -n '1,160p' app/services/api_tokens.py

echo
echo "===== ALL DB_PATH REFERENCES ====="
grep -RInE 'DB_PATH|ai-defense\.db|sqlite3\.connect' app \
  --include='*.py' 2>/dev/null

echo
echo "===== EXTERNAL INTEGRATION CONFIGURATION REFERENCES ====="
grep -RInE 'WAZUH|SMTP|WEBHOOK|NOTIFICATION|OLLAMA|API_KEY|TOKEN' \
  app/core app/services app/agents \
  --include='*.py' 2>/dev/null | head -100
```

DB のパスは環境変数ではなく、`analysis_history.py` に決め打ちで書かれていて、API のトークンの管理も同じ `DB_PATH` を使っていました。**ポートだけを 8001 に変えて起動すると、本番の DB につながってしまいます。** 見張りの履歴と通知の Outbox は、DB のパスを引数で受け取る作りです。

## 1.2　起動のときの処理と外への接続

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== CONFIGURATION FIELD NAMES ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.core.config import Settings
for name in sorted(Settings.model_fields):
    print(name)
PY

echo
echo "===== BACKGROUND WORKER STARTUP REFERENCES ====="
grep -RInE 'create_task|BackgroundTasks|notification_worker|start.*worker|asyncio\.create|APScheduler|scheduler' \
  app --include='*.py' 2>/dev/null | head -100

echo
echo "===== WAZUH AND SMTP CALL SITES ====="
grep -RInE 'fetch.*event|WazuhClient|SMTP\(|sendmail|send_message|notification_outbox|process.*outbox' \
  app --include='*.py' 2>/dev/null | head -100

echo
echo "===== RUNTIME WRITE LOCATIONS ====="
find /opt/ai-defense-manager -maxdepth 2 -type d \
  \( -name data -o -name logs -o -name cache -o -name __pycache__ \) \
  -printf '%M %u:%g %p\n' 2>/dev/null
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SETTINGS IMPLEMENTATION ====="
sed -n '1,180p' app/core/config.py

echo
echo "===== NOTIFICATION OUTBOX INITIALIZATION CALLS ====="
grep -RIn 'initialize_notification_outbox' app \
  --include='*.py' 2>/dev/null || true

echo
echo "===== NOTIFICATION WORKER CLI ====="
sed -n '1,130p' app/cli/notification_worker.py

echo
echo "===== NOTIFICATION WORKER EXECUTION ====="
sed -n '1,180p' app/services/notification_worker.py

echo
echo "===== SYSTEMD BACKGROUND SERVICES ====="
systemctl list-units --type=service --all --no-pager \
  | grep -Ei 'ai-defense|notification|dependency|wazuh' || true
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SAFE SETTINGS DEFAULTS ====="
sed -n '1,180p' app/core/config.py \
  | sed -E 's/(password|token|secret|key)([[:space:]]*:[^=]*=[[:space:]]*).*/\1\2[REDACTED]/I'

echo
echo "===== AUXILIARY SYSTEMD UNIT FILES ====="
for unit in \
  ai-defense-notification-worker.service \
  ai-defense-dependency-monitor.service \
  ai-defense-execution-timeout.service; do
  echo "--- $unit ---"
  systemctl cat "$unit" 2>/dev/null \
    | sed -E 's/(PASSWORD|TOKEN|SECRET|API_KEY)=.*/\1=[REDACTED]/I'
done

echo
echo "===== RELATED TIMERS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'ai-defense|notification|dependency|execution' || true
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== TIMER DEFINITIONS ====="
for unit in \
  ai-defense-notification-worker.timer \
  ai-defense-dependency-monitor.timer \
  ai-defense-execution-timeout.timer; do
  echo "--- $unit ---"
  systemctl cat "$unit" 2>/dev/null
done

echo
echo "===== APPLICATION SETTINGS DEFAULTS ====="
sed -n '1,150p' app/core/config.py

echo
echo "===== CURRENT SERVICE ENVIRONMENT FILE NAMES ====="
systemctl show ai-defense-manager.service \
  -p EnvironmentFiles --no-pager
```

通知のワーカーは FastAPI の起動のときには動かず、別の CLI として動きます。補助のサービスそのものは `inactive dead` ですが、対応する systemd のタイマーは動いていて、本番の DB を操作しています。

| 処理 | 実行の間隔 |
|---|---:|
| 通知のワーカー | 1分 |
| 実行のタイムアウトの監視 | 1分 |
| 外の依存の見張り | 5分 |

API の設定では SMTP は既定で無効ですが、Wazuh Relay と Ollama の接続先は設定されています。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== AI ANALYSIS SERVICE ====="
sed -n '1,280p' app/services/ai_analysis.py

echo
echo "===== ANALYSIS ORCHESTRATOR ====="
sed -n '1,300p' app/agents/security_analysis_orchestrator.py

echo
echo "===== OLLAMA / HTTP CLIENT CALL SITES ====="
grep -RInE 'ollama|AsyncClient|httpx\.|requests\.|urllib|urlopen|ClientSession' \
  app --include='*.py' 2>/dev/null | head -140

echo
echo "===== ANALYSIS TEST MOCKS ====="
grep -RInE 'patch.*ai_analysis|AsyncMock|MockTransport|respx|ollama|analyze_events' \
  tests/test_security_analysis_orchestrator.py \
  tests/test_security_analysis_api.py \
  tests --include='test_*.py' 2>/dev/null | head -100
```

脅威の分析は `app/services/ai_analysis.py` から Ollama に、Wazuh の連携は `app/services/wazuh_relay.py` から Relay に HTTP でつなぎます。シャドウの環境では、どちらも思いがけずつながらないようにします。

## 1.3　容量と使うバックアップ

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== FILESYSTEM CAPACITY ====="
df -h /opt /var/tmp

echo
echo "===== PROJECT SIZE (EXCLUDING VENV/CACHE) ====="
du -sh \
  app tests config logs \
  requirements.lock 2>/dev/null

echo
echo "===== VENV SIZE ====="
du -sh venv 2>/dev/null

echo
echo "===== PROJECT TOP-LEVEL PERMISSIONS ====="
stat -c '%A %U:%G %n' \
  /opt/ai-defense-manager \
  /opt/ai-defense-manager/app \
  /opt/ai-defense-manager/tests \
  /opt/ai-defense-manager/config \
  /opt/ai-defense-manager/venv \
  /opt/ai-defense-manager/data

echo
echo "===== SERVICE USER WRITE ACCESS ====="
for path in /opt/ai-defense-manager /var/tmp /opt/ai-defense-manager/logs; do
  if runuser -u ai-defense -- test -w "$path"; then
    echo "WRITABLE: $path"
  else
    echo "NOT_WRITABLE: $path"
  fi
done

echo
echo "===== SOURCE FILE COUNT ====="
find app -type f -name '*.py' | wc -l
```

空きは 39 GB、アプリケーションのソースは約 560 KB（Python のソース39ファイル）でした。

> **注意：** バックアップは `root:root`・`600` なので、`ai-defense` のユーザーでは読めません。次の手順は root で実行します。

> **実行先：VM 230**

```bash
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

path = Path(
    "/var/backups/ai-defense-manager/daily/"
    "ai-defense-20261127T213153Z.db"
)
conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)

try:
    print("BACKUP_EXISTS:", path.is_file())
    print("BACKUP_SIZE:", path.stat().st_size)
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])

    tables = [
        row[0]
        for row in conn.execute(
            "SELECT name FROM sqlite_master "
            "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
        )
    ]
    print("TABLE_COUNT:", len(tables))

    for table in tables:
        count = conn.execute(
            f'SELECT COUNT(*) FROM "{table}"'
        ).fetchone()[0]
        print(f"ROWS_{table}: {count}")
finally:
    conn.close()
PY
```

最新のバックアップは `integrity_check = ok`、196,608 bytes、10の表でした。

> **注意：** このバックアップには、本番の API のトークンのハッシュ（`api_tokens` の2件）が入っています。シャドウの DB にそのまま写すと、本番で発行したトークンがシャドウの環境でも使えます。シャドウの環境は `127.0.0.1` だけで待ち受けるので外からは使えませんが、そのことを踏まえて扱ってください。

# 第2章　シャドウの環境を作る

## 2.1　ディレクトリ

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

if [ -e "$SHADOW" ]; then
  echo "ABORT: shadow path already exists"
  stat -c '%A %U:%G %n' "$SHADOW"
  exit 1
fi

install -d -o root -g ai-defense -m 0750 "$SHADOW"
install -d -o root -g ai-defense -m 0750 "$SHADOW/app"
install -d -o ai-defense -g ai-defense -m 0700 "$SHADOW/data"

echo "===== CREATED SHADOW DIRECTORIES ====="
stat -c '%A %U:%G %n' "$SHADOW" "$SHADOW/app" "$SHADOW/data"

echo
echo "===== SERVICE USER ACCESS ====="
runuser -u ai-defense -- test -r "$SHADOW/app" \
  && echo "APP_DIR_READABLE: yes"
runuser -u ai-defense -- test -w "$SHADOW/data" \
  && echo "DATA_DIR_WRITABLE: yes"
```

アプリケーションの置き場は `root:ai-defense` で読み取りのみ、DB の置き場は `ai-defense:ai-defense` で書き込めます。

## 2.2　ソースのコピーと DB のパスの切り替え

venv は写さず、既存の Python の環境をそのまま使います。

> **実行先：VM 230**

```bash
set -e

SRC=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

cp -a "$SRC/app/." "$SHADOW/app/"
cp -a "$SRC/requirements.lock" "$SHADOW/"

echo "===== COPIED SOURCE ====="
find "$SHADOW/app" -type f | wc -l
du -sh "$SHADOW/app"
stat -c '%A %U:%G %n' "$SHADOW/app" "$SHADOW/requirements.lock"

echo
echo "===== SERVICE USER READ ACCESS ====="
runuser -u ai-defense -- test -r "$SHADOW/requirements.lock"
runuser -u ai-defense -- test -r "$SHADOW/app/agents/security_report.py"
echo "SOURCE_READABLE: yes"

echo
echo "===== SHADOW DATABASE PATH IN SOURCE ====="
grep -R -n --include='*.py' \
  'DB_PATH[[:space:]]*=' "$SHADOW/app"
```

79個のファイルが写り、`ai-defense` のユーザーから読めました。DB のパスの定義は `analysis_history.py` の1か所で、ほかのモジュールはこの `DB_PATH` を import して使うため、ここを変えれば同じコピーの中の DB の利用先がすべて切り替わります。コピーの中のこの1行だけを変えます。

> **実行先：VM 230**

```bash
set -e

FILE=/var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
OLD='DB_PATH = Path("/opt/ai-defense-manager/data/ai-defense.db")'
NEW='DB_PATH = Path("/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db")'

grep -Fqx "$OLD" "$FILE" || {
  echo "ABORT: expected original DB_PATH not found"
  exit 1
}

sed -i "s|$OLD|$NEW|" "$FILE"

echo "===== SHADOW DB PATH ====="
grep -n '^DB_PATH' "$FILE"

echo
echo "===== PRODUCTION SOURCE UNCHANGED ====="
grep -n '^DB_PATH' \
  /opt/ai-defense-manager/app/services/analysis_history.py
```

シャドウの DB のパスに切り替わり、本番のソースは元のパスのままでした。

## 2.3　DB のコピー

> **実行先：VM 230**

```bash
set -e

BACKUP=/var/backups/ai-defense-manager/daily/ai-defense-20261127T213153Z.db
SHADOW=/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db

test -f "$BACKUP"
test ! -e "$SHADOW"

install -o ai-defense -g ai-defense -m 0600 "$BACKUP" "$SHADOW"

echo "===== SHADOW DATABASE METADATA ====="
stat -c 'PATH=%n SIZE=%s OWNER=%U:%G MODE=%a' "$SHADOW"

echo
echo "===== SHADOW DATABASE VALIDATION ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$SHADOW" <<'PY'
import sqlite3
import sys

path = sys.argv[1]
conn = sqlite3.connect(f"file:{path}?mode=ro", uri=True)
try:
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
    tables = [
        row[0] for row in conn.execute(
            "SELECT name FROM sqlite_master "
            "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
        )
    ]
    print("TABLE_COUNT:", len(tables))
    for table in tables:
        count = conn.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
        print(f"ROWS_{table}: {count}")
finally:
    conn.close()
PY
```

シャドウの DB は `integrity_check` が `ok`、10の表、すべての表の件数がバックアップと一致し、持ち主は `ai-defense:ai-defense` でした。

## 2.4　起動する前の確認

> **実行先：VM 230**

```bash
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== HARDCODED PRODUCTION DATABASE PATHS ====="
grep -R -n --include='*.py' \
  '/opt/ai-defense-manager/data/ai-defense.db' \
  "$SHADOW/app" || true

echo
echo "===== DATABASE PATH IMPORTS ====="
grep -R -n --include='*.py' \
  'from app.services.analysis_history import.*DB_PATH\|import DB_PATH' \
  "$SHADOW/app" || true

echo
echo "===== APPLICATION LIFESPAN AND STARTUP ====="
grep -n -A100 -B15 \
  'lifespan\|startup\|initialize_database\|initialize_api_token_store' \
  "$SHADOW/app/main.py"

echo
echo "===== BACKGROUND TASK AND WORKER STARTUP REFERENCES ====="
grep -R -n --include='*.py' \
  'create_task\|BackgroundTasks\|notification_worker\|dependency_monitor\|execution_timeout' \
  "$SHADOW/app/main.py" "$SHADOW/app"

echo
echo "===== EXTERNAL SERVICE DEFAULTS (NAMES ONLY) ====="
grep -n -E \
  'ollama_base_url|wazuh_base_url|wazuh_relay_base_url|smtp_enabled|smtp_host|postgres_host' \
  "$SHADOW/app/core/config.py"
```

> **実行先：VM 230**

```bash
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DATABASE INITIALIZATION AND MIGRATION ====="
sed -n '1,280p' "$SHADOW/app/services/analysis_history.py"

echo
echo "===== API ANALYSIS EXTERNAL CALL PATHS ====="
grep -n -E -B4 -A8 \
  'httpx|AsyncClient|ollama|wazuh|relay|requests\.' \
  "$SHADOW/app/services/ai_analysis.py" \
  "$SHADOW/app/api/analysis.py" \
  "$SHADOW/app/api/wazuh.py" 2>/dev/null | head -120

echo
echo "===== CONFIGURATION ENVIRONMENT OVERRIDES ====="
sed -n '1,100p' "$SHADOW/app/core/config.py"

echo
echo "===== SHADOW DB PATH CONSISTENCY ====="
grep -R -n --include='*.py' \
  'DB_PATH[[:space:]]*=' "$SHADOW/app"

echo
echo "===== SHADOW DB AND SOURCE OWNERSHIP ====="
stat -c '%A %U:%G %n' \
  "$SHADOW" "$SHADOW/app" "$SHADOW/data" \
  "$SHADOW/data/ai-defense-shadow.db"
```

FastAPI の起動のときの処理は `initialize_database()` と `initialize_api_token_store()` だけで、通知のワーカーや見張りを自動で動かす処理はありません。`api/dependencies.py`・`api_tokens.py`・`readiness.py` は、コピーの中の `analysis_history.DB_PATH` を使います。

> **実行先：VM 230**

```bash
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== EXECUTION SCHEMA MIGRATION ====="
grep -n -A240 -B20 \
  'def migrate_execution_schema' \
  "$SHADOW/app/services/execution_gateway.py"

echo
echo "===== EXECUTION TABLE DDL REFERENCES ====="
grep -n -E -B5 -A12 \
  'CREATE TABLE|ALTER TABLE|DROP TABLE|RENAME TO|INSERT INTO.*execution' \
  "$SHADOW/app/services/execution_gateway.py" | head -180

echo
echo "===== SHADOW DB EXECUTION SCHEMA ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - \
  "$SHADOW/data/ai-defense-shadow.db" <<'PY'
import sqlite3
import sys

conn = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
try:
    row = conn.execute(
        "SELECT sql FROM sqlite_master "
        "WHERE type='table' AND name='execution_records'"
    ).fetchone()
    print(row[0] if row else "execution_records: NOT FOUND")
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
finally:
    conn.close()
PY
```

起動のときには、シャドウの DB で表の作成（`CREATE TABLE IF NOT EXISTS`）、`audit_logs.reason` の確認、`migrate_execution_schema()` が行われます。`execution_records` には必要な4つの状態がすべてあり、移行の関数はそのまま戻るので、表の作り直しは起きません。

# 第3章　シャドウの API を起動する

Ollama・Wazuh Relay の接続先は `127.0.0.1:1`（つながらない先）にし、SMTP は無効にして、`127.0.0.1:8001` で起動します。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
PYTHON=/opt/ai-defense-manager/venv/bin/python
UVICORN=/opt/ai-defense-manager/venv/bin/uvicorn

echo "===== PRE-START CHECK ====="
if ss -ltn | grep -q '127.0.0.1:8001'; then
  echo "ABORT: port 8001 is already occupied"
  exit 1
fi

runuser -u ai-defense -- test -r "$SHADOW/app/main.py"
runuser -u ai-defense -- test -w "$SHADOW/data"
"$PYTHON" -m pip check

echo
echo "===== START ISOLATED API ====="
runuser -u ai-defense -- sh -c "
  cd '$SHADOW'
  env \
    PYTHONPATH='$SHADOW' \
    AIDM_API_HOST=127.0.0.1 \
    AIDM_API_PORT=8001 \
    AIDM_OLLAMA_BASE_URL=http://127.0.0.1:1/ \
    AIDM_WAZUH_RELAY_BASE_URL=https://127.0.0.1:1/ \
    AIDM_SMTP_ENABLED=false \
    nohup '$UVICORN' app.main:app \
      --app-dir '$SHADOW' \
      --host 127.0.0.1 \
      --port 8001 \
      --limit-concurrency 4 \
      --backlog 16 \
      --timeout-keep-alive 5 \
      > '$SHADOW/data/uvicorn.log' 2>&1 \
      < /dev/null &
  echo \$! > '$SHADOW/data/uvicorn.pid'
"

sleep 2

echo
echo "===== SHADOW PROCESS ====="
PID=$(cat "$SHADOW/data/uvicorn.pid")
ps -p "$PID" -o pid,user,lstart,etime,args

echo
echo "===== LISTENER ====="
ss -ltnp | grep '127.0.0.1:8001' || true

echo
echo "===== HEALTH ====="
curl --max-time 3 -sS -i http://127.0.0.1:8001/health

echo
echo "===== READINESS ====="
curl --max-time 3 -sS -i http://127.0.0.1:8001/ready

echo
echo "===== RECENT SHADOW LOG ====="
tail -30 "$SHADOW/data/uvicorn.log"
```

| 項目 | 結果 |
|---|---|
| PID | 21984（ユーザー `ai-defense`） |
| 待ち受け | `127.0.0.1:8001` |
| `/health`・`/ready` | どちらも HTTP 200 |
| 起動のときの DB の初期化 | 成功、エラーなし |

> **実行先：VM 230**

```bash
SHADOW=/var/tmp/ai-defense-manager-shadow
DB="$SHADOW/data/ai-defense-shadow.db"

echo "===== SHADOW PROCESS ====="
PID=$(cat "$SHADOW/data/uvicorn.pid")
ps -p "$PID" -o pid,user,etime,args

echo
echo "===== PRODUCTION PROCESS ====="
ps -p 724 -o pid,user,lstart,etime,args

echo
echo "===== SHADOW AUTHENTICATION TEST ====="
curl --max-time 5 -sS -i \
  http://127.0.0.1:8001/api/v1/wazuh/events

echo
echo "===== PRODUCTION HEALTH ====="
curl --max-time 5 -sS -i http://127.0.0.1:8000/health

echo
echo "===== SHADOW DATABASE COUNTS ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$DB" <<'PY'
import sqlite3
import sys

conn = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
try:
    print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
    for table in (
        "analysis_runs", "analysis_evidence", "action_proposals",
        "action_approvals", "audit_logs", "execution_records",
        "notification_outbox",
    ):
        count = conn.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
        print(f"ROWS_{table}: {count}")
finally:
    conn.close()
PY
```

| 確かめた項目 | 結果 |
|---|---|
| シャドウの API の認証なしのアクセス | `401 Unauthorized`（`WWW-Authenticate: Bearer`） |
| 本番の API（8000番） | HTTP 200 |
| 本番の PID 724 | 動き続けている |
| シャドウの DB | `integrity_check=ok`、件数は変わらない |

# おわりに

第96部で、本番から切り離したシャドウの環境を作りました。

| 項目 | 結果 |
|---|---|
| 置き場 | `/var/tmp/ai-defense-manager-shadow` |
| DB | 最新のバックアップのコピー（`ai-defense-shadow.db`） |
| DB のパス | コピーの中の `analysis_history.py` の1行だけを変更 |
| 外への接続 | Ollama・Wazuh Relay はつながらない先、SMTP は無効 |
| シャドウの API | `127.0.0.1:8001`（PID 21984）、`/ready` は 200 |
| 本番 | PID 724・8000番は変えていない |

次の第97部では、シャドウの環境で検証用のトークンを使い、5番目のエージェントのレポートを HTTP で確かめます。
