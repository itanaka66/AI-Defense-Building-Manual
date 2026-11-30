---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 96: Building the Shadow Environment"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 96 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 95 we confirmed that the running API (PID 724) does not use the new code on disk. Here, to check the new code without stopping production, we build a verification environment separated from production (the shadow environment).

| Item | Production | Shadow |
|---|---|---|
| Listening | `127.0.0.1:8000` | `127.0.0.1:8001` (not exposed externally) |
| Source | `/opt/ai-defense-manager` | a copy such as `/var/tmp/ai-defense-manager-shadow/app` |
| DB | `/opt/ai-defense-manager/data/ai-defense.db` | `/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db` (a copy of the backup) |
| User | `ai-defense` | `ai-defense` |
| External connections | Ollama, Wazuh Relay, SMTP | all disabled (set to destinations that cannot be reached) |

The production process, port 8000, systemd settings and timers are not touched.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Investigating What Needs Separating

## 1.1 Listening and the DB Location

> **Run on: VM 230**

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

The current API listens only on `127.0.0.1:8000`, and the Nginx, Caddy and HAProxy settings have no forwarding to port 8000.

> **Run on: VM 230**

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

> **Run on: VM 230**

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

The DB path is not an environment variable but hard-coded in `analysis_history.py`, and API token management uses the same `DB_PATH`. **Starting it with only the port changed to 8001 would connect to the production DB.** The monitoring history and the notification Outbox are designed to receive the DB path as an argument.

## 1.2 Processing at Startup and External Connections

> **Run on: VM 230**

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

> **Run on: VM 230**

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

> **Run on: VM 230**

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

> **Run on: VM 230**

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

The notification worker does not run when FastAPI starts; it runs as a separate CLI. The auxiliary services themselves are `inactive dead`, but the corresponding systemd timers are running and operate on the production DB.

| Processing | Interval |
|---|---:|
| Notification worker | 1 minute |
| Execution timeout watch | 1 minute |
| External dependency monitoring | 5 minutes |

In the API settings SMTP is disabled by default, but destinations for the Wazuh Relay and Ollama are configured.

> **Run on: VM 230**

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

Threat analysis connects to Ollama over HTTP from `app/services/ai_analysis.py`, and the Wazuh integration connects to the Relay from `app/services/wazuh_relay.py`. In the shadow environment, we make sure neither connects unexpectedly.

## 1.3 Capacity and the Backup to Use

> **Run on: VM 230**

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

There was 39 GB free, and the application source was about 560 KB (39 Python source files).

> **Caution:** The backups are `root:root`, `600`, so they cannot be read by the `ai-defense` user. Run the next step as root.

> **Run on: VM 230**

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

The latest backup had `integrity_check = ok`, 196,608 bytes and 10 tables.

> **Caution:** This backup contains the hashes of the production API tokens (the 2 rows in `api_tokens`). Copying it as is into the shadow DB means tokens issued in production can also be used in the shadow environment. The shadow environment listens only on `127.0.0.1`, so it cannot be used from outside, but handle it with that in mind.

# Chapter 2: Building the Shadow Environment

## 2.1 Directories

> **Run on: VM 230**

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

The application location is `root:ai-defense` and read-only; the DB location is `ai-defense:ai-defense` and writable.

## 2.2 Copying the Source and Switching the DB Path

The venv is not copied; the existing Python environment is used as is.

> **Run on: VM 230**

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

79 files were copied and could be read by the `ai-defense` user. The DB path is defined in one place in `analysis_history.py`, and other modules import and use this `DB_PATH`, so changing it switches every DB user within the same copy. We change only this one line in the copy.

> **Run on: VM 230**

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

It switched to the shadow DB path, and the production source kept the original path.

## 2.3 Copying the DB

> **Run on: VM 230**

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

The shadow DB had `integrity_check` `ok`, 10 tables, row counts in every table matching the backup, and owner `ai-defense:ai-defense`.

## 2.4 Checks Before Starting

> **Run on: VM 230**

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

> **Run on: VM 230**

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

FastAPI's startup processing is only `initialize_database()` and `initialize_api_token_store()`, with no processing that automatically runs the notification worker or monitoring. `api/dependencies.py`, `api_tokens.py` and `readiness.py` use `analysis_history.DB_PATH` within the copy.

> **Run on: VM 230**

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

At startup, the shadow DB gets table creation (`CREATE TABLE IF NOT EXISTS`), a check of `audit_logs.reason`, and `migrate_execution_schema()`. `execution_records` already has all 4 required states, so the migration function returns immediately and the table is not rebuilt.

# Chapter 3: Starting the Shadow API

We set the Ollama and Wazuh Relay destinations to `127.0.0.1:1` (a destination that cannot be reached), disable SMTP, and start it on `127.0.0.1:8001`.

> **Run on: VM 230**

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

| Item | Result |
|---|---|
| PID | 21984 (user `ai-defense`) |
| Listening | `127.0.0.1:8001` |
| `/health` and `/ready` | both HTTP 200 |
| DB initialization at startup | succeeded, no errors |

> **Run on: VM 230**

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

| Item checked | Result |
|---|---|
| Access to the shadow API without authentication | `401 Unauthorized` (`WWW-Authenticate: Bearer`) |
| Production API (port 8000) | HTTP 200 |
| Production PID 724 | still running |
| Shadow DB | `integrity_check=ok`, row counts unchanged |

# Closing Notes

In Part 96 we built a shadow environment separated from production.

| Item | Result |
|---|---|
| Location | `/var/tmp/ai-defense-manager-shadow` |
| DB | a copy of the latest backup (`ai-defense-shadow.db`) |
| DB path | only one line in `analysis_history.py` in the copy was changed |
| External connections | Ollama and the Wazuh Relay point to unreachable destinations; SMTP is disabled |
| Shadow API | `127.0.0.1:8001` (PID 21984), `/ready` is 200 |
| Production | PID 724 and port 8000 unchanged |

In the next part, Part 97, we use a verification token in the shadow environment and check the fifth agent's report over HTTP.
