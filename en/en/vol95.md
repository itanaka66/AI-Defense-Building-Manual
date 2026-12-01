---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 95: The Mismatch Between the Running API and the Code on Disk"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 95 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 94 we built SecurityReportAgent, but the running API service has not been restarted. Here we examine, without restarting the service, whether the running API uses the new code. We also carry out the checks before putting it into production (DB backup, syntax, routes, dependency packages).

Apart from creating one backup, every step in this part is read-only.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root; depending on the step, run as the `ai-defense` user from root with `runuser -u ai-defense`)

# Chapter 1: Examining the Running API

## 1.1 `/openapi.json` and `/ready`

> **Run on: VM 230**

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

> **Run on: VM 230**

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

`/openapi.json` was 404. `app/main.py` specifies `docs_url=None`, `redoc_url=None` and `openapi_url=None`, a design that does not publish OpenAPI, so this is the correct behavior.

> **Run on: VM 230**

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

> **Run on: VM 230**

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

`/health` was 200, but `/ready` (built in Part 85), which is defined in `app/main.py` on disk, was 404 in the running API.

## 1.2 Start Time and Update Times

> **Run on: VM 230**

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

| Target | Time (UTC) |
|---|---|
| Start of the running service (PID 724) | November 27, 10:49 |
| Update of `app/main.py` | November 27, 11:38 |
| Update of the fifth agent's files | November 27, 21:16 |

The source code had been updated after the running service started.

> **Run on: VM 230**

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

> **Run on: VM 230**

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

Python normally reads `.py` files without memory-mapping them, so the process's memory map does not reveal which sources were read. The service is a single Uvicorn process (PID 724) managed by systemd, with DoS countermeasures such as `--limit-concurrency 8`, `Restart=on-failure`, and a 90-second grace period when stopping.

## 1.3 DB Processing at Startup

We check in advance what would happen to the DB on a restart.

> **Run on: VM 230**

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

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== EXECUTION SCHEMA MIGRATION ====="
sed -n '1,180p' app/services/execution_gateway.py

echo
echo "===== MIGRATION TESTS ====="
grep -R -n -E 'migrate_execution_schema|execution_records_new|legacy|migration' \
  tests | head -100
```

`api_tokens` and others use `CREATE TABLE IF NOT EXISTS`, so normal initialization keeps the existing DB. The migration of `execution_records` rebuilds the table while keeping the data, in a `BEGIN IMMEDIATE` transaction (Part 79).

> **Run on: VM 230**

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

The production DB was 192,512 bytes, with `execution_records` present and all required state constraints in place.

## 1.4 Routes and Authentication

> **Run on: VM 230**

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

> **Run on: VM 230**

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

The report goes into the responses of `POST /api/v1/analysis` (`analyze` scope) and `POST /api/v1/wazuh/analyze`. Authentication is `Authorization: Bearer ...`; tokens are not stored in plain text and are matched by SHA-256 hash.

# Chapter 2: Refreshing the DB Backup

> **Run on: VM 230**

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

> **Run on: VM 230**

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

The latest daily backup was at 20:24 UTC and the production DB was updated at 21:26 UTC. The backup does not contain the latest state of the production DB.

> **Run on: VM 230**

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

> **Run on: VM 230**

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

The DB was `wal`, `integrity_check` was `ok`, and it was `ai-defense:ai-defense`, `600`. The backup history showed two failures during the work in Part 93 (readonly database at 20:17:39, and changing the owner of the WAL file at 20:23:24), followed by successes at 20:19:01 and 20:24:30. Before putting it into production, we create one new backup.

> **Run on: VM 230**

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

The backup `ai-defense-20261127T213153Z.db` (196,608 bytes) was created, with `Result=success` and exit status `0`.

> **Run on: VM 230**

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

The production DB and the latest backup both had `integrity_check` `ok`, and the number of tables (10, excluding internal tables) and each table's row count matched.

# Chapter 3: Checks Before Putting It into Production

## 3.1 File Permissions and Import

> **Run on: VM 230**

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

> **Run on: VM 230**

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

As the same `ai-defense` user as the production service, `SecurityReportAgent`, `SecurityAnalysisOrchestrator` and `SecurityReport` could be imported and created.

## 3.2 Files Changed After Startup

> **Run on: VM 230**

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

> **Run on: VM 230**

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

After PID 724 started (10:49:21 UTC on November 27), the following files were updated. **Not only the fifth agent, but also the monitoring, notification and `/ready` changes are not in the running process.**

- `app/services/readiness.py`
- `app/services/dependency_monitor.py`
- `app/main.py`
- `app/api/dependencies.py`
- `app/services/dependency_history.py`
- `app/services/notification_outbox.py`
- `app/services/smtp_notification.py`
- `app/core/config.py`
- `app/services/notification_worker.py`
- the fifth agent's four files

The monitoring (Parts 86–87) and the notification worker (Part 92) run from systemd timers as CLIs separate from the API process, so they run with the new code on disk.

## 3.3 Syntax Check

> **Run on: VM 230**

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

> **Run on: VM 230**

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

Reading as the `ai-defense` user and compiling in memory, we confirmed that the syntax of all 15 files in total is correct (no `.pyc` is written).

## 3.4 Loading Settings and Routes

> **Run on: VM 230**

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

As in Part 78, in FastAPI 0.165.0 routers registered with `include_router()` are processed lazily as `_IncludedRouter` and do not show up when simply listing `app.routes`, so we trace the internals to check.

> **Run on: VM 230**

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

All three, `POST /api/v1/analysis`, `GET /api/v1/wazuh/events` and `POST /api/v1/wazuh/analyze`, were found.

> **Caution:** This script prints `ALL_EXPECTED_FOUND` as `False`. That is because `route.path` already includes the prefix and the script adds the prefix again before comparing; it is a mistake on the script's side.

## 3.5 The Authentication Entry Point and the Response Model

> **Run on: VM 230**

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

All three were `401 EXPECTED`, and unauthenticated requests did not proceed to analysis or fetching from Wazuh.

> **Run on: VM 230**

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

The results were `RESPONSE_MODEL_HAS_REPORT: True`, `REPORT_MODEL_FIELDS: 18` and `REPORT_AGENT_IMPORT: OK`.

## 3.6 Creating a Report and Converting It to JSON

Without using the production DB, we create test events and analysis results only in memory.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SECURITY REPORT TEST FIXTURES ====="
sed -n '1,260p' tests/test_security_report_agent.py
```

> **Run on: VM 230**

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

Creating the report, converting it to JSON and the JSON round trip all passed, and the number of events, evidence IDs, severity and policy decision were consistent.

## 3.7 The Production State and Dependency Packages

> **Run on: VM 230**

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

`/health` was 200, the three APIs were 401 without authentication, PID 724 and its start time were unchanged, and the service remained `active`.

> **Run on: VM 230**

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

| Package | Installed version | `requirements.lock` |
|---|---:|---|
| FastAPI | 0.165.0 | matches |
| Starlette | 1.10.0 | matches |
| Pydantic | 2.14.4 | matches |
| pydantic-settings | 2.16.3 | matches |
| Uvicorn | 0.54.0 | matches |
| HTTPX | 0.28.1 | matches |

`pip check` reported `No broken requirements found.` The pip cache warning is because the `ai-defense` user cannot write to the cache directory, and does not affect the result.

# Closing Notes

In Part 95 we confirmed that the running API does not use the new code on disk, and completed the checks before putting it into production.

| Item | Result |
|---|---|
| Running API | PID 724 (started 10:49 UTC on November 27), `/ready` is 404; changes made after startup are not in it |
| DB | created a new backup, matching production |
| Syntax, import, routes, authentication entry point | all normal |
| Response model | includes `report` (18 fields) |
| Dependency packages | match `requirements.lock`; `pip check` is normal |
| Deployment to production | not yet (the service has not been restarted) |

In the next part, Part 96, to check the new code without stopping production, we build an isolated verification environment (the shadow environment).
