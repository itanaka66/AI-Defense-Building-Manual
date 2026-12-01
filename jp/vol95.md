---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第95部　動いている API とディスクのコードの食い違い"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第95部です。第94部で SecurityReportAgent を作りましたが、動いている API のサービスは再起動していません。ここでは、動いている API が新しいコードを使っているかを、サービスを再起動せずに調べます。あわせて、本番に入れる前の確認（DB のバックアップ・構文・ルート・依存のパッケージ）を行います。

この部の手順は、バックアップを1つ作るほかは、すべて読み取り専用です。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root。手順によって、root から `runuser -u ai-defense` で `ai-defense` のユーザーとして実行します）

# 第1章　動いている API を調べる

## 1.1　`/openapi.json` と `/ready`

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SERVICE STATUS ====="
systemctl is-active ai-defense-manager.service
systemctl show ai-defense-manager.service \
  -p MainPID -p ExecMainStartTimestamp -p ActiveEnterTimestamp

echo
echo "===== LOCAL API OPENAPI REPORT SCHEMA ====="
curl -fsS --max-time 5 http://127.0.0.1:8000/openapi.json \
  | /opt/ai-defense-manager/venv/bin/python -c '
import json, sys
data = json.load(sys.stdin)
schemas = data.get("components", {}).get("schemas", {})
for name, schema in schemas.items():
    if name == "SecurityAnalysisResponse":
        props = schema.get("properties", {})
        print("SCHEMA_FOUND:", name)
        print("REPORT_FIELD_PRESENT:", "report" in props)
        print("FIELDS:", ", ".join(props.keys()))
        break
else:
    print("SCHEMA_NOT_FOUND")
'

echo
echo "===== DISK SCHEMA REPORT FIELD ====="
grep -n -E 'report: SecurityReport|def from_result' \
  app/schemas/security_analysis_response.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== FASTAPI APP CONFIG ====="
grep -R -n -E 'FastAPI\(|openapi_url|docs_url|redoc_url|include_router|app\.get\(' \
  app/main.py app/api 2>/dev/null | head -100

echo
echo "===== LOCAL ROOT RESPONSE ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/ | head -20

echo
echo "===== API ROUTE DECLARATIONS ====="
grep -R -n -E '@router\.(get|post)|@app\.(get|post)' \
  app/api | head -100
```

`/openapi.json` は 404 でした。`app/main.py` で `docs_url=None`・`redoc_url=None`・`openapi_url=None` が指定されていて、OpenAPI を公開しない作りなので、これは正しい動きです。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== HEALTH ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/health | head -20

echo
echo "===== READINESS ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/ready | head -20

echo
echo "===== RUNNING PROCESS ====="
ps -p 724 -o pid,lstart,etime,args

echo
echo "===== SERVICE EXECUTION CONFIG ====="
systemctl show ai-defense-manager.service \
  -p WorkingDirectory -p ExecStart -p User -p MainPID
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== MAIN.PY HEALTH / READY IMPLEMENTATION ====="
sed -n '95,155p' app/main.py

echo
echo "===== SYSTEMD EXECUTION DETAILS ====="
systemctl show ai-defense-manager.service \
  -p ExecStart -p Environment -p EnvironmentFiles \
  -p WorkingDirectory -p User -p MainPID

echo
echo "===== RUNNING PROCESS FULL COMMAND ====="
tr '\0' ' ' < /proc/724/cmdline
echo

echo
echo "===== ROUTE REGISTRATION IN SOURCE ====="
grep -R -n -E '"/ready"|"/health"' app
```

`/health` は 200 でしたが、ディスクの `app/main.py` に定義のある `/ready`（第85部で作成）が、動いている API では 404 でした。

## 1.2　起動の時刻と更新の時刻

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== PROCESS START ====="
ps -p 724 -o pid,lstart,etime

echo
echo "===== SOURCE FILE TIMESTAMPS ====="
stat -c '%n | modified=%y | size=%s' \
  app/main.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py \
  app/agents/security_report.py \
  app/schemas/security_report.py

echo
echo "===== SERVICE START ====="
systemctl show ai-defense-manager.service \
  -p ExecMainStartTimestamp -p ActiveEnterTimestamp
```

| 対象 | 時刻（UTC） |
|---|---|
| 動いているサービス（PID 724）の起動 | 11月27日 10:49 |
| `app/main.py` の更新 | 11月27日 11:38 |
| 5番目のエージェントの関係のファイルの更新 | 11月27日 21:16 |

ソースのコードは、動いているサービスの起動よりあとに更新されていました。

> **実行先：VM 230**

```bash
echo "===== PROCESS MODULE / FILE REFERENCES ====="
grep -E 'app/(main|agents/security_analysis_orchestrator|agents/security_report|schemas/security_analysis_response|schemas/security_report)\.py' \
  /proc/724/maps | head -30

echo
echo "===== PROCESS OPEN FILES ====="
ls -l /proc/724/fd 2>/dev/null \
  | grep -E 'ai-defense|security_report|security_analysis' \
  | head -30

echo
echo "===== PROCESS ENVIRONMENT KEYS (NAMES ONLY) ====="
tr '\0' '\n' < /proc/724/environ \
  | sed 's/=.*//' \
  | sort \
  | grep -E 'PYTHON|UVICORN|APP|ENV' || true
```

> **実行先：VM 230**

```bash
echo "===== SYSTEMD RESTART POLICY ====="
systemctl show ai-defense-manager.service \
  -p Restart -p RestartSec -p KillSignal \
  -p TimeoutStopUSec -p TimeoutStartUSec

echo
echo "===== SERVICE UNIT ====="
systemctl cat ai-defense-manager.service \
  | sed -E 's/(TOKEN|PASSWORD|SECRET|KEY)=.*/\1=[REDACTED]/I'

echo
echo "===== UVICORN PROCESS TREE ====="
ps -eo pid,ppid,lstart,args \
  | grep -E '[u]vicorn|[g]unicorn|[p]ython.*app.main'
```

Python は普通 `.py` のファイルをメモリにマップせずに読むので、プロセスのメモリのマップから読んだソースは分かりません。サービスは systemd が管理する1つの Uvicorn のプロセス（PID 724）で、`--limit-concurrency 8` などの DoS の対策の設定、`Restart=on-failure`、止めるときの猶予90秒が設定されています。

## 1.3　起動のときの DB の処理

再起動したときに DB に何が起きるかを、先に確かめておきます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DATABASE INITIALIZATION ====="
grep -R -n -E 'def initialize_database|def initialize_api_token_store|CREATE TABLE|DROP TABLE|ALTER TABLE|INSERT OR IGNORE|CREATE INDEX' \
  app | head -160

echo
echo "===== INITIALIZATION IMPLEMENTATIONS ====="
grep -R -l -E 'def initialize_database|def initialize_api_token_store' app \
  | while read -r file; do
      echo
      echo "--- $file ---"
      grep -n -A100 -B10 -E 'def initialize_database|def initialize_api_token_store' "$file"
    done
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== EXECUTION SCHEMA MIGRATION ====="
sed -n '1,180p' app/services/execution_gateway.py

echo
echo "===== MIGRATION TESTS ====="
grep -R -n -E 'migrate_execution_schema|execution_records_new|legacy|migration' \
  tests | head -100
```

`api_tokens` などは `CREATE TABLE IF NOT EXISTS` で、通常の初期化は既存の DB を保ちます。`execution_records` の移行は、`BEGIN IMMEDIATE` のトランザクションでデータを保ちながら作り直す作りです（第79部）。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

db = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{db}?mode=ro"

conn = sqlite3.connect(uri, uri=True)
try:
    print("DB_EXISTS:", db.exists())
    print("DB_SIZE_BYTES:", db.stat().st_size)

    row = conn.execute("""
        SELECT sql
        FROM sqlite_master
        WHERE type = 'table' AND name = 'execution_records'
    """).fetchone()

    if row is None:
        print("EXECUTION_RECORDS: ABSENT")
        print("MIGRATION_REQUIRED: TABLE_CREATION_ONLY")
    else:
        sql = row[0] or ""
        required = (
            "'cancel_requested'", "'cancelled'",
            "'timed_out'", "'recovery_required'",
        )
        missing = [value for value in required if value not in sql.lower()]
        print("EXECUTION_RECORDS: PRESENT")
        print("REQUIRED_STATUSES_PRESENT:", not missing)
        print("MISSING_STATUSES:", ",".join(missing) if missing else "NONE")
        print("ROW_COUNT:", conn.execute(
            "SELECT COUNT(*) FROM execution_records"
        ).fetchone()[0])

    print("INTEGRITY_CHECK:", conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0])
finally:
    conn.close()
PY
```

本番の DB は 192,512 bytes で、`execution_records` があり、必須の状態の制約もすべてそろっていました。

## 1.4　ルートと認証

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== ANALYSIS ROUTE ====="
sed -n '1,130p' app/api/analysis.py

echo
echo "===== WAZUH ROUTE ====="
sed -n '1,110p' app/api/wazuh.py

echo
echo "===== AUTHENTICATION DEPENDENCIES ====="
grep -R -n -E 'def require_|Security\(|Depends\(.*token|APIKeyHeader|HTTPBearer|require_scope' \
  app | grep -v __pycache__ | head -100
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== API AUTH IMPLEMENTATION ====="
sed -n '1,220p' app/core/api_auth.py

echo
echo "===== TOKEN STORE CONFIGURATION ====="
sed -n '1,65p' app/services/api_tokens.py

echo
echo "===== AUTH TEST COVERAGE ====="
grep -R -n -E 'Authorization|Bearer|require_scope|insufficient.scope|invalid.token' \
  tests/test_security_analysis_api.py tests/test_api_auth.py 2>/dev/null \
  | head -100
```

レポートは `POST /api/v1/analysis`（`analyze` の権限）と `POST /api/v1/wazuh/analyze` のレスポンスに入ります。認証は `Authorization: Bearer ...` で、トークンは平文で保存せず SHA-256 のハッシュで照らし合わせます。

# 第2章　DB のバックアップを新しくする

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== BACKUP RELATED PATHS ====="
find /opt/ai-defense-manager /var/backups \
  -maxdepth 3 -type f \
  \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' -o -name '*.backup' \) \
  -printf '%TY-%Tm-%Td %TH:%TM %s bytes %p\n' \
  2>/dev/null | sort -r | head -30

echo
echo "===== BACKUP RELATED SYSTEMD UNITS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'backup|sqlite|database' || true

echo
echo "===== CURRENT DB WAL FILES ====="
ls -l --time-style=long-iso \
  data/ai-defense.db \
  data/ai-defense.db-wal \
  data/ai-defense.db-shm \
  2>/dev/null
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SQLITE INTEGRITY ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

paths = [
    Path("/opt/ai-defense-manager/data/ai-defense.db"),
    Path("/var/backups/ai-defense-manager/daily/ai-defense-20261127T202430Z.db"),
    Path("/var/backups/ai-defense-manager/daily/ai-defense-20261127T201901Z.db"),
]
for path in paths:
    print(f"\nDB: {path}")
    if not path.is_file():
        print("STATUS: MISSING")
        continue
    uri = path.resolve().as_uri() + "?mode=ro"
    try:
        with sqlite3.connect(uri, uri=True) as conn:
            print("INTEGRITY:", conn.execute("PRAGMA integrity_check").fetchone()[0])
            tables = conn.execute(
                "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
            ).fetchall()
            print("TABLE_COUNT:", len(tables))
            print("TABLES:", ", ".join(row[0] for row in tables))
    except Exception as exc:
        print("ERROR:", type(exc).__name__, str(exc))
PY

echo
echo "===== BACKUP TIMER ====="
systemctl show ai-defense-db-backup.timer \
  -p ActiveState -p Unit -p OnCalendar -p LastTriggerUSec -p NextElapseUSecRealtime

echo
echo "===== BACKUP SERVICE EXECUTION CONFIG ====="
systemctl show ai-defense-db-backup.service \
  -p User -p Group -p ExecStart -p Type -p Result -p ExecMainStatus
```

最新の日次のバックアップは 20:24 UTC、本番の DB の更新は 21:26 UTC でした。バックアップは本番の DB の最新の状態を含んでいません。

> **実行先：VM 230**

```bash
echo "===== BACKUP SCRIPT ====="
sed -n '1,260p' /usr/local/sbin/ai-defense-db-backup

echo
echo "===== BACKUP SERVICE ====="
systemctl cat ai-defense-db-backup.service

echo
echo "===== BACKUP TIMER ====="
systemctl cat ai-defense-db-backup.timer

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
stat -c '%A %a %U:%G %n' \
  /var/backups/ai-defense-manager \
  /var/backups/ai-defense-manager/daily

echo
echo "===== BACKUP FILE PERMISSIONS ====="
find /var/backups/ai-defense-manager -maxdepth 2 -type f \
  -name '*.db' -printf '%M %u:%g %s %p\n' 2>/dev/null | sort
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== DATABASE FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %s %n' \
  data/ai-defense.db \
  data/ai-defense.db-wal \
  data/ai-defense.db-shm 2>/dev/null

echo
echo "===== DATABASE JOURNAL MODE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

p = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = p.resolve().as_uri() + "?mode=ro"
con = sqlite3.connect(uri, uri=True, timeout=5)
try:
    print("JOURNAL_MODE:", con.execute("PRAGMA journal_mode").fetchone()[0])
    print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
    print("PAGE_COUNT:", con.execute("PRAGMA page_count").fetchone()[0])
    print("FREELIST_COUNT:", con.execute("PRAGMA freelist_count").fetchone()[0])
finally:
    con.close()
PY

echo
echo "===== BACKUP HISTORY ====="
journalctl -u ai-defense-db-backup.service \
  --no-pager -n 30 -o short-iso
```

DB は `wal`・`integrity_check` は `ok`・`ai-defense:ai-defense`・`600` でした。バックアップの履歴は、第93部の作業のときの失敗2回（20:17:39 の readonly database、20:23:24 の WAL のファイルの持ち主の変更）のあと、20:19:01 と 20:24:30 に成功していました。本番に入れる前に、新しいバックアップを1つ作ります。

> **実行先：VM 230**

```bash
systemctl start ai-defense-db-backup.service

echo "===== BACKUP RESULT ====="
systemctl show ai-defense-db-backup.service \
  -p Result -p ExecMainStatus -p ExecMainStartTimestamp

echo
echo "===== LATEST BACKUP ====="
find /var/backups/ai-defense-manager/daily \
  -maxdepth 1 -type f -name 'ai-defense-*.db' \
  -printf '%T@ %s %p\n' | sort -nr | head -3

echo
echo "===== BACKUP LOG ====="
journalctl -u ai-defense-db-backup.service \
  --no-pager -n 12 -o short-iso
```

バックアップ `ai-defense-20261127T213153Z.db`（196,608 bytes）ができ、`Result=success`・終了の状態 `0` でした。

> **実行先：VM 230**

```bash
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

paths = {
    "PRODUCTION": Path("/opt/ai-defense-manager/data/ai-defense.db"),
    "BACKUP": Path("/var/backups/ai-defense-manager/daily/ai-defense-20261127T213153Z.db"),
}

results = {}

for label, path in paths.items():
    con = sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)
    try:
        integrity = con.execute("PRAGMA integrity_check").fetchone()[0]
        tables = [
            row[0] for row in con.execute(
                "SELECT name FROM sqlite_master "
                "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
            )
        ]
        counts = {
            table: con.execute(
                f'SELECT COUNT(*) FROM "{table}"'
            ).fetchone()[0]
            for table in tables
        }
        results[label] = (integrity, tables, counts)
        print(f"===== {label} =====")
        print("INTEGRITY:", integrity)
        print("TABLE_COUNT:", len(tables))
        for table in tables:
            print(f"ROWS_{table}: {counts[table]}")
    finally:
        con.close()

print("===== COMPARISON =====")
print("TABLES_MATCH:", results["PRODUCTION"][1] == results["BACKUP"][1])
print("ROW_COUNTS_MATCH:", results["PRODUCTION"][2] == results["BACKUP"][2])
print("BOTH_INTEGRITY_OK:", all(r[0] == "ok" for r in results.values()))
PY
```

本番の DB と最新のバックアップは、どちらも `integrity_check` が `ok` で、表の数（10、内部の表を除く）とそれぞれの件数が一致しました。

# 第3章　本番に入れる前の確認

## 3.1　ファイルの権限と import

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== FIFTH AGENT FILES ====="
for f in \
  app/agents/security_report.py \
  app/schemas/security_report.py \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py \
  tests/test_security_report_agent.py
do
  stat -c '%A %a %U:%G %s %y %n' "$f"
  namei -l "$f" | tail -n 6
  echo
done

echo "===== SERVICE USER READ ACCESS ====="
runuser -u ai-defense -- test -r app/agents/security_report.py \
  && echo "security_report.py: READABLE" \
  || echo "security_report.py: NOT_READABLE"

runuser -u ai-defense -- test -r app/schemas/security_report.py \
  && echo "security_report schema: READABLE" \
  || echo "security_report schema: NOT_READABLE"

runuser -u ai-defense -- test -r app/agents/security_analysis_orchestrator.py \
  && echo "orchestrator: READABLE" \
  || echo "orchestrator: NOT_READABLE"

runuser -u ai-defense -- test -r app/schemas/security_analysis_response.py \
  && echo "response schema: READABLE" \
  || echo "response schema: NOT_READABLE"
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sys

sys.path.insert(0, "/opt/ai-defense-manager")

from app.agents.security_report import SecurityReportAgent
from app.agents.security_analysis_orchestrator import (
    SecurityAnalysisOrchestrator,
)
from app.schemas.security_report import SecurityReport
from app.schemas.security_analysis_response import (
    SecurityAnalysisResponse,
)

print("SECURITY_REPORT_AGENT_IMPORT: OK")
print("ORCHESTRATOR_IMPORT: OK")
print("SECURITY_REPORT_SCHEMA_IMPORT: OK")
print("API_RESPONSE_SCHEMA_IMPORT: OK")

orchestrator = SecurityAnalysisOrchestrator()
print("ORCHESTRATOR_CONSTRUCTION: OK")
print("REPORT_AGENT_TYPE:", type(orchestrator._report_agent).__name__)
print("REPORT_SCHEMA_FIELDS:", len(SecurityReport.model_fields))
print("RESPONSE_HAS_REPORT_FIELD:", "report" in SecurityAnalysisResponse.model_fields)
PY
```

本番のサービスと同じ `ai-defense` のユーザーで、`SecurityReportAgent`・`SecurityAnalysisOrchestrator`・`SecurityReport` の import と生成ができました。

## 3.2　起動のあとに変わったファイル

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== LIVE HEALTH ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/health \
  | head -12

echo
echo "===== LIVE READINESS ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/ready \
  | head -12

echo
echo "===== LIVE ANALYSIS ROUTES ====="
curl -sS -i --max-time 5 http://127.0.0.1:8000/openapi.json \
  | head -8

echo
echo "===== DISK ROUTE DEFINITIONS ====="
grep -n -E '@app\.(get|post)|include_router|docs_url|openapi_url' \
  app/main.py app/api/analysis.py app/api/wazuh.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"

echo "===== RUNNING PROCESS ====="
ps -p "$PID" -o pid,lstart,etime,args

echo
echo "===== SERVICE START TIME ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p MainPID -p ExecMainStartTimestamp

echo
echo "===== PYTHON FILES MODIFIED AFTER PROCESS START ====="
find app -type f -name '*.py' \
  -newermt '2026-11-27 10:49:22 UTC' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' \
  | sort

echo
echo "===== FIFTH AGENT SOURCE FILES ====="
stat -c '%y %s %n' \
  app/agents/security_report.py \
  app/schemas/security_report.py \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py
```

PID 724 の起動（11月27日 10:49:21 UTC）のあとに、次のファイルが更新されていました。**5番目のエージェントだけでなく、見張り・通知・`/ready` の変更も、動いているプロセスには入っていません。**

- `app/services/readiness.py`
- `app/services/dependency_monitor.py`
- `app/main.py`
- `app/api/dependencies.py`
- `app/services/dependency_history.py`
- `app/services/notification_outbox.py`
- `app/services/smtp_notification.py`
- `app/core/config.py`
- `app/services/notification_worker.py`
- 5番目のエージェントの関係の4つのファイル

見張り（第86部〜第87部）と通知のワーカー（第92部）は、API のプロセスとは別の CLI として systemd のタイマーから動くので、ディスクの新しいコードで動いています。

## 3.3　構文の確認

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== PYTHON SYNTAX CHECK ====="
runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

files = [
    Path("app/services/readiness.py"),
    Path("app/services/dependency_monitor.py"),
    Path("app/main.py"),
    Path("app/api/dependencies.py"),
    Path("app/services/dependency_history.py"),
    Path("app/services/notification_outbox.py"),
    Path("app/cli/notification_worker.py"),
    Path("app/services/smtp_notification.py"),
    Path("app/core/config.py"),
    Path("app/services/notification_worker.py"),
    Path("app/agents/security_report.py"),
    Path("app/schemas/security_report.py"),
    Path("app/agents/security_analysis_orchestrator.py"),
    Path("app/schemas/security_analysis_response.py"),
]

failed = []
for path in files:
    try:
        compile(path.read_text(), str(path), "exec")
        print("OK:", path)
    except Exception as exc:
        failed.append((path, type(exc).__name__, str(exc)))
        print("FAIL:", path, type(exc).__name__, str(exc))

print("FILES_CHECKED:", len(files))
print("FAILURES:", len(failed))
raise SystemExit(1 if failed else 0)
PY
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/dependency_monitor.py")
try:
    compile(path.read_text(), str(path), "exec")
    print("SYNTAX: OK")
    print("FILE:", path)
except Exception as exc:
    print("SYNTAX: FAIL")
    print(type(exc).__name__ + ":", str(exc))
    raise SystemExit(1)
PY
```

`ai-defense` のユーザーで読み、メモリの上でコンパイルして、合わせて15のファイルの構文がすべて正しいことを確かめました（`.pyc` は書きません）。

## 3.4　設定の読み込みとルート

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SYSTEMD RUNTIME CONFIG ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p WorkingDirectory -p ExecStart -p EnvironmentFiles

echo
echo "===== CONFIG STRUCTURE (NAMES ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import ast
from pathlib import Path

path = Path("app/core/config.py")
tree = ast.parse(path.read_text())

for node in ast.walk(tree):
    if isinstance(node, ast.ClassDef):
        print("CLASS:", node.name)
        for item in node.body:
            if isinstance(item, ast.AnnAssign) and isinstance(item.target, ast.Name):
                print("  FIELD:", item.target.id)
            elif isinstance(item, ast.Assign):
                for target in item.targets:
                    if isinstance(target, ast.Name):
                        print("  SETTING:", target.id)

print("CONFIG_SYNTAX: OK")
PY

echo
echo "===== ENVIRONMENT FILE METADATA (NO CONTENT) ====="
systemctl show ai-defense-manager.service -p EnvironmentFiles --value
```

第78部と同じく、FastAPI 0.165.0 では `include_router()` で登録したルーターが `_IncludedRouter` として遅れて処理され、`app.routes` を単純に並べるだけでは見えないので、内部をたどって確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.main import app

expected = {
    "/api/v1/analysis",
    "/api/v1/wazuh/events",
    "/api/v1/wazuh/analyze",
}
found = set()

for index, wrapper in enumerate(app.router.routes):
    original = getattr(wrapper, "original_router", None)
    if original is None:
        continue

    print(f"INCLUDED_ROUTER_{index}:")
    print("  PREFIX:", getattr(original, "prefix", None))

    for route in getattr(original, "routes", []):
        path = getattr(route, "path", None)
        methods = sorted(getattr(route, "methods", []) or [])
        print(" ", ",".join(methods), path)
        if path:
            prefix = getattr(original, "prefix", "")
            found.add(prefix.rstrip("/") + path)

print("\nEXPECTED_ROUTE_CHECKS:")
for path in sorted(expected):
    print(path, "FOUND" if path in found else "MISSING")

print("ALL_EXPECTED_FOUND:", expected.issubset(found))
PY
```

`POST /api/v1/analysis`・`GET /api/v1/wazuh/events`・`POST /api/v1/wazuh/analyze` の3つが見つかりました。

> **注意：** このスクリプトの `ALL_EXPECTED_FOUND` は `False` と出ます。`route.path` にすでにプレフィックスが含まれているのに、さらにプレフィックスを足して比べているためで、スクリプトの側の誤りです。

## 3.5　認証の入口とレスポンスのモデル

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import httpx
from app.main import app

async def main():
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(
        transport=transport,
        base_url="http://testserver",
    ) as client:
        checks = [
            ("POST", "/api/v1/analysis", {}),
            ("GET", "/api/v1/wazuh/events", None),
            ("POST", "/api/v1/wazuh/analyze", {}),
        ]

        failures = 0
        for method, path, payload in checks:
            response = await client.request(
                method,
                path,
                json=payload if payload is not None else None,
            )
            ok = response.status_code == 401
            print(
                f"{method} {path}: HTTP {response.status_code}",
                "EXPECTED" if ok else "UNEXPECTED",
            )
            failures += not ok

        print("AUTH_ENTRY_CHECK:", "PASS" if failures == 0 else "FAIL")
        if failures:
            raise SystemExit(1)

asyncio.run(main())
PY
```

3つとも `401 EXPECTED` で、認証の無いリクエストは分析や Wazuh の取得に進みませんでした。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from uuid import uuid4

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_analysis_response import SecurityAnalysisResponse
from app.schemas.security_report import SecurityReport
from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
from app.agents.security_report import SecurityReportAgent
from app.schemas.security_event import SecurityEvent

print("RESPONSE_MODEL_HAS_REPORT:",
      "report" in SecurityAnalysisResponse.model_fields)
print("REPORT_MODEL_FIELDS:", len(SecurityReport.model_fields))
print("REPORT_AGENT_IMPORT: OK")
print("CHECK_COMPLETE")
PY
```

`RESPONSE_MODEL_HAS_REPORT: True`・`REPORT_MODEL_FIELDS: 18`・`REPORT_AGENT_IMPORT: OK` でした。

## 3.6　レポートを作って JSON にする

本番の DB を使わず、テスト用のイベントと分析の結果をメモリの上だけで作ります。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SECURITY REPORT TEST FIXTURES ====="
sed -n '1,260p' tests/test_security_report_agent.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import json
from datetime import datetime, timezone
from uuid import uuid4

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
from app.agents.security_report import SecurityReportAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
from app.schemas.security_analysis_response import SecurityAnalysisResponse

event_id = uuid4()
event = SecurityEvent(
    event_id=event_id,
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    event_category="authentication",
    event_summary="Synthetic integration test",
)
request = AIAnalysisRequest(events=[event], requested_language="ja")
proposal = AIAnalysisProposal(
    summary="統合テスト用分析",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id],
    recommended_action=RecommendedAction.NO_ACTION,
    reasoning="合成イベントによる検証",
)
correlation = IncidentCorrelationResult(
    clusters=(),
    uncorrelated_event_ids=(event_id,),
)
policy = DefensePolicyDecision(
    allowed=True,
    reason="No action required",
    action_proposal=None,
)

report = SecurityReportAgent().generate(
    request, proposal, correlation, policy
)
payload = report.model_dump(mode="json")
encoded = report.model_dump_json()
decoded = json.loads(encoded)

assert decoded["event_count"] == 1
assert decoded["severity"] == "high"
assert decoded["requested_language"] == "ja"
assert decoded["evidence_event_ids"] == [str(event_id)]
assert payload["policy_allowed"] is True

print("REPORT_GENERATION: PASS")
print("JSON_SERIALIZATION: PASS")
print("JSON_ROUNDTRIP: PASS")
print("EVENT_COUNT:", decoded["event_count"])
print("SEVERITY:", decoded["severity"])
print("EVIDENCE_COUNT:", len(decoded["evidence_event_ids"]))
print("POLICY_ALLOWED:", decoded["policy_allowed"])
print("CHECK_COMPLETE")
PY
```

レポートの作成・JSON への変換・JSON の往復の変換がすべて合格し、イベントの数・証拠の ID・重大度・ポリシーの判定が整っていました。

## 3.7　本番の状態と依存のパッケージ

> **実行先：VM 230**

```bash
echo "===== LIVE HEALTH ====="
curl -sS -o /tmp/aidm-health-check.txt \
  -w 'HTTP_STATUS: %{http_code}\n' \
  http://127.0.0.1:8000/health
cat /tmp/aidm-health-check.txt
rm -f /tmp/aidm-health-check.txt

echo
echo "===== LIVE API AUTH GATES ====="
for endpoint in \
  "/api/v1/analysis" \
  "/api/v1/wazuh/events" \
  "/api/v1/wazuh/analyze"
do
  case "$endpoint" in
    "/api/v1/wazuh/events")
      method="GET"
      curl -sS -o /dev/null -w "$method $endpoint -> HTTP %{http_code}\n" \
        "http://127.0.0.1:8000$endpoint"
      ;;
    *)
      method="POST"
      curl -sS -o /dev/null -w "$method $endpoint -> HTTP %{http_code}\n" \
        -X POST -H 'Content-Type: application/json' -d '{}' \
        "http://127.0.0.1:8000$endpoint"
      ;;
  esac
done

echo
echo "===== SERVICE PID / START TIME ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ExecMainStartTimestamp -p ActiveState
```

`/health` は 200、3つの API は未認証で 401、PID 724 と起動の時刻は変わらず、サービスは `active` のままでした。

> **実行先：VM 230**

```bash
echo "===== PYTHON DEPENDENCY CONSISTENCY ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python -m pip check

echo
echo "===== CORE PACKAGE VERSIONS ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from importlib.metadata import version, PackageNotFoundError

for package in (
    "fastapi",
    "starlette",
    "pydantic",
    "pydantic-settings",
    "uvicorn",
    "httpx",
):
    try:
        print(f"{package}: {version(package)}")
    except PackageNotFoundError:
        print(f"{package}: NOT_INSTALLED")
PY

echo
echo "===== REQUIREMENTS LOCK REFERENCES ====="
grep -nEi '^(fastapi|starlette|pydantic|pydantic-settings|uvicorn|httpx)([=<>!~; ]|$)' \
  /opt/ai-defense-manager/requirements.lock || true
```

| パッケージ | 入っている版 | `requirements.lock` |
|---|---:|---|
| FastAPI | 0.165.0 | 一致 |
| Starlette | 1.10.0 | 一致 |
| Pydantic | 2.14.4 | 一致 |
| pydantic-settings | 2.16.3 | 一致 |
| Uvicorn | 0.54.0 | 一致 |
| HTTPX | 0.28.1 | 一致 |

`pip check` は `No broken requirements found.` でした。pip のキャッシュの警告は、`ai-defense` のユーザーがキャッシュのディレクトリに書き込めないためで、結果には関係ありません。

# おわりに

第95部で、動いている API がディスクの新しいコードを使っていないことを確かめ、本番に入れる前の確認を済ませました。

| 項目 | 結果 |
|---|---|
| 動いている API | PID 724（11月27日 10:49 UTC 起動）、`/ready` が 404。起動のあとの変更が入っていない |
| DB | 新しいバックアップを作成、本番と一致 |
| 構文・import・ルート・認証の入口 | すべて正常 |
| レスポンスのモデル | `report` を含む（18項目） |
| 依存のパッケージ | `requirements.lock` と一致、`pip check` は正常 |
| 本番への反映 | まだ（サービスは再起動していない） |

次の第96部では、本番を止めずに新しいコードを確かめるため、隔離した検証の環境（シャドウの環境）を作ります。
