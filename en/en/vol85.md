---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 85: Running the Full Test Suite and Checking Readiness (/ready)"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 85 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". So far we have built into the AI Defense Manager analysis, approval, the execution gateway, recovery, the Wazuh integration and watching for execution timeouts. Here we do the following.

1. Review the current implementation and tests, and run all tests in the correct Python environment
2. Identify what is missing for production operation: monitoring, failure detection and notification
3. Add `/ready`, which reports that the DB is ready for use, separately from the process being alive (`/health`)

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The Current Implementation and Tests

## 1.1 Reviewing the Implementation

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== SOURCE CHANGE STATUS ====="
git status --short 2>/dev/null || echo "Git status unavailable"

echo
echo "===== ANALYSIS HISTORY / POLICY IMPLEMENTATION ====="
rg -n -C 2 \
  'def save_analysis|policy_decision|ActionProposal|NO_ACTION|not_required|rejected' \
  app tests 2>/dev/null | head -65

echo
echo "===== RELEVANT SOURCE FILES ====="
find app tests -maxdepth 4 -type f \
  \( -iname '*analysis*' -o -iname '*wazuh*' -o -iname '*policy*' -o -iname '*schema*' \) \
  -printf '%p\n' 2>/dev/null | head -45

echo
echo "===== INSPECTION COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== ANALYSIS HISTORY: REMAINDER ====="
sed -n '130,340p' app/services/analysis_history.py

echo
echo "===== SECURITY ANALYSIS RESPONSE ====="
sed -n '1,260p' app/schemas/security_analysis_response.py

echo
echo "===== API TEST COVERAGE ====="
sed -n '1,280p' tests/test_security_analysis_api.py

echo
echo "===== HISTORY POLICY TEST REMAINDER ====="
sed -n '130,320p' tests/test_analysis_history_policy.py

echo
echo "===== RESPONSE / HISTORY REFERENCES ====="
rg -n 'SecurityAnalysisResponse|from_result|correlation|policy_decision|save_analysis' \
  app tests | head -100

echo
echo "===== INSPECTION COMPLETE ====="
```

Both the analysis API and the Wazuh API returned a response with the proposal (`proposal`), correlation (`correlation`) and the server-side defense decision (`policy_decision`), and the history was saved as `pending`, `rejected` or `not_required` based on the defense decision (Part 72).

## 1.2 Testing with the Correct Python

Ubuntu has no command called `python`, and the system Python 3.12.3 does not have `pydantic`. We test in the same virtual environment as the service (`/opt/ai-defense-manager/venv`).

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== PROJECT PYTHON ENVIRONMENTS ====="
for p in \
  /opt/ai-defense-manager/.venv/bin/python \
  /opt/ai-defense-manager/venv/bin/python \
  /opt/venv/bin/python
do
  if [ -x "$p" ]; then
    echo "FOUND: $p"
    "$p" --version
    "$p" -c 'import pydantic; print("pydantic:", pydantic.__version__)' 2>&1
  fi
done

echo
echo "===== SERVICE EXECUTABLE ====="
systemctl show ai-defense-manager.service \
  --property=ExecStart --no-pager

echo
echo "===== PROJECT ROOT ====="
ls -ld .venv venv pyproject.toml requirements.txt 2>/dev/null
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== POLICY / HISTORY / ORCHESTRATOR TESTS ====="
./venv/bin/python -m unittest -v \
  tests.test_analysis_history_policy \
  tests.test_security_analysis_orchestrator

echo
echo "===== TEST RUN COMPLETE ====="
```

The 12 tests for the defense decision, history saving and the orchestration agent passed. We confirmed that the AI's recommendation alone does not become an executable action; the server-side defense decision and human approval are required.

## 1.3 The Overall Structure and All Tests

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== APPLICATION MODULES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | sort | head -100

echo
echo "===== TEST MODULES ====="
find tests -maxdepth 2 -type f -name 'test_*.py' \
  | sort | head -100

echo
echo "===== API ROUTES ====="
grep -RnhE '^[[:space:]]*@.*\.(get|post|put|patch|delete)' \
  app/api --include='*.py' 2>/dev/null | head -60

echo
echo "===== CLI / BACKGROUND SERVICES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | grep -E '/(cli|services)/' | sort | head -80

echo
echo "===== INVENTORY COMPLETE ====="
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -p 'test_*.py' 2>&1 \
  | tail -35

echo
echo "===== TEST RUN COMPLETE ====="
```

All 207 passed. `StarletteDeprecationWarning` is a warning, not a failure.

# Chapter 2: What Is Missing for Operations

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== APPLICATION ROUTER REGISTRATION ====="
grep -nE 'include_router|FastAPI\(|lifespan|middleware' app/main.py

echo
echo "===== API ENDPOINTS ====="
grep -RnhE '@router\.(get|post|put|patch|delete)\(' app/api \
  --include='*.py' | sort

echo
echo "===== MONITORING / NOTIFICATION IMPLEMENTATION ====="
grep -RilE 'prometheus|metrics|health|readiness|alert|notification|webhook|heartbeat' \
  app tests --include='*.py' | head -25

echo
echo "===== SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend --no-pager \
  | grep -E 'ai-defense|uvicorn' | head -25

echo
echo "===== PROJECT TOP LEVEL ====="
find . -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | sort
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== MAIN APPLICATION ====="
sed -n '1,180p' app/main.py

echo
echo "===== CONFIGURATION ====="
sed -n '1,200p' app/core/config.py

echo
echo "===== API AUTHENTICATION ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== ROUTE PATHS ====="
grep -RnE '@router\.(get|post|put|patch|delete)' app/api \
  --include='*.py' -A4 | head -100

echo
echo "===== HEALTH / READINESS REFERENCES ====="
grep -RniE 'health|readiness|liveness|startup|dependency check' \
  app tests --include='*.py' | head -60
```

| Item | Current state |
|---|---|
| API routers | four: analysis, Wazuh, approval and recovery |
| systemd | the main service, the execution timeout watch and FSS verification |
| Monitoring of external services, notification, heartbeat | none |
| `/health` | only returns a fixed `status: ok` and the version; it might answer healthy even when the DB is unusable |

Leaving the existing `/health` unchanged, we separate being alive (liveness) from being ready for use (readiness).

# Chapter 3: Adding /ready

## 3.1 How the DB Is Organized

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== DATABASE PATHS / CONNECTION FUNCTIONS ====="
grep -RnE 'DB_PATH|DATABASE_PATH|sqlite3\.connect|def _connect|def initialize_database|def initialize_api_token_store' \
  app/services app/core --include='*.py' | head -70

echo
echo "===== DATABASE CONFIGURATION REFERENCES ====="
grep -RnE 'analysis\.db|api.token|data/|sqlite' \
  app/services app/core --include='*.py' | head -70

echo
echo "===== HEALTH TEST REFERENCES ====="
grep -RnE '(/health|health\()|status.*ok|readiness|liveness' \
  tests --include='*.py' | head -70

echo
echo "===== SERVICE USER AND RESTRICTIONS ====="
systemctl show ai-defense-manager.service \
  --property=User --property=Group --property=ProtectSystem \
  --property=ReadWritePaths --property=ReadOnlyPaths --no-pager
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== ANALYSIS HISTORY CONNECTION ====="
sed -n '1,135p' app/services/analysis_history.py

echo
echo "===== API TOKEN CONNECTION ====="
sed -n '1,75p' app/services/api_tokens.py

echo
echo "===== DATABASE TABLE DEFINITIONS ====="
grep -nE 'CREATE TABLE|CREATE INDEX|CREATE UNIQUE INDEX' \
  app/services/analysis_history.py app/services/execution_gateway.py \
  app/services/api_tokens.py | head -70

echo
echo "===== EXISTING MAIN TEST STRUCTURE ====="
ls tests/test_*main* tests/test_*health* 2>/dev/null || true
```

The analysis history, approvals, API tokens and execution records are all in a single SQLite DB (`ai-defense.db`). The readiness check does not call the existing `_connect()` or `initialize_database()` (because they apply the usual connection settings and initialization). It uses a separate read-only connection dedicated to monitoring (SQLite `mode=ro`).

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION TABLE SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== PRODUCTION DATABASE FILE ====="
if [ -f /opt/ai-defense-manager/data/ai-defense.db ]; then
  stat -c 'exists=%F owner=%U group=%G mode=%a size=%s bytes' \
    /opt/ai-defense-manager/data/ai-defense.db
else
  echo "DATABASE FILE NOT FOUND"
fi

echo
echo "===== SQLITE READ-ONLY TABLE INVENTORY ====="
./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

p = Path("/opt/ai-defense-manager/data/ai-defense.db")
if not p.is_file():
    print("DATABASE_NOT_FOUND")
else:
    try:
        conn = sqlite3.connect(f"file:{p}?mode=ro", uri=True, timeout=3)
        rows = conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
        ).fetchall()
        print("\n".join(row[0] for row in rows))
        conn.close()
    except sqlite3.Error as exc:
        print(f"READ_ONLY_CHECK_FAILED: {type(exc).__name__}")
PY
```

The production DB had all 7 required tables, and the read-only connection also succeeded.

## 3.2 Building and Testing It

| Item | Details |
|---|---|
| `/health` | unchanged (whether the process is alive) |
| `/ready` | new; opens the DB with `mode=ro`, returns `200` if the required tables exist, and `503` if the DB is missing or tables are missing |
| Authentication | unchanged |

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

# 1. Read-only DB diagnostics module
cat > app/services/readiness.py <<'PY'
import sqlite3
from pathlib import Path

from app.services.analysis_history import DB_PATH


REQUIRED_TABLES = frozenset({
    "analysis_runs",
    "analysis_evidence",
    "action_proposals",
    "action_approvals",
    "audit_logs",
    "api_tokens",
    "execution_records",
})


def check_database_readiness(db_path: Path = DB_PATH) -> bool:
    """Check required tables through a strictly read-only SQLite connection."""
    try:
        uri = f"{db_path.resolve().as_uri()}?mode=ro"
        conn = sqlite3.connect(uri, uri=True, timeout=2.0)
        try:
            conn.execute("PRAGMA query_only = ON")
            tables = {
                row[0]
                for row in conn.execute(
                    "SELECT name FROM sqlite_master WHERE type='table'"
                ).fetchall()
            }
            if not REQUIRED_TABLES.issubset(tables):
                return False
            conn.execute("SELECT 1").fetchone()
            return True
        finally:
            conn.close()
    except (sqlite3.Error, OSError, ValueError):
        return False
PY

# 2. /ready endpoint registration
./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/main.py")
source = path.read_text()

if "from fastapi import FastAPI, Request, HTTPException" not in source:
    source = source.replace(
        "from fastapi import FastAPI, Request",
        "from fastapi import FastAPI, Request, HTTPException",
        1,
    )

if "from app.services.readiness import check_database_readiness" not in source:
    source = source.replace(
        "from app.services.api_tokens import initialize_api_token_store",
        "from app.services.api_tokens import initialize_api_token_store\n"
        "from app.services.readiness import check_database_readiness",
        1,
    )

route = '''

@app.get("/ready")
async def readiness():
    if not check_database_readiness():
        raise HTTPException(
            status_code=503,
            detail="Service dependencies are not ready",
        )
    return {
        "status": "ready",
        "service": "ai-defense-manager",
        "version": settings.app_version,
    }
'''

if '@app.get("/ready")' not in source:
    if '@app.get("/health")' not in source:
        raise SystemExit("Health route anchor not found; no route added")
    source = source.rstrip() + route + "\n"

path.write_text(source)
PY

# 3. Readiness tests using temporary databases only
cat > tests/test_readiness.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path

from app.services.readiness import (
    REQUIRED_TABLES,
    check_database_readiness,
)


class TestDatabaseReadiness(unittest.TestCase):
    def test_missing_database_is_not_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "missing.db"
            self.assertFalse(check_database_readiness(path))
            self.assertFalse(path.exists())

    def test_missing_required_table_is_not_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "partial.db"
            with sqlite3.connect(path) as conn:
                conn.execute("CREATE TABLE analysis_runs (id INTEGER)")
            self.assertFalse(check_database_readiness(path))

    def test_all_required_tables_are_ready(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "ready.db"
            with sqlite3.connect(path) as conn:
                for table in REQUIRED_TABLES:
                    conn.execute(f'CREATE TABLE "{table}" (id INTEGER)')
            self.assertTrue(check_database_readiness(path))


if __name__ == "__main__":
    unittest.main()
PY

# 4. Focused tests
echo "===== READINESS TESTS ====="
./venv/bin/python -m unittest -v tests.test_readiness
```

The 3 readiness tests (DB missing, required tables missing, all present) passed. They were checked using only a temporary DB.

## 3.3 All Tests and an HTTP Check

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== FULL TEST SUITE ====="
./venv/bin/python -m unittest discover -s tests -p 'test_*.py' 2>&1 \
  | tail -30

echo
echo "===== HEALTH / READINESS HTTP TEST ====="
./venv/bin/python - <<'PY'
from fastapi.testclient import TestClient
from app.main import app

with TestClient(app) as client:
    for path in ("/health", "/ready"):
        response = client.get(path)
        print(f"{path}: HTTP {response.status_code}")
        print(response.json())
PY

echo
echo "===== VALIDATION COMPLETE ====="
```

All 210 passed, `/health` returned `200` (`status: ok`) and `/ready` returned `200` (`status: ready`).

> **Caution:** The `TestClient` used in this check runs the application's lifespan, so `initialize_database()` and `initialize_api_token_store()` were run **against the production DB**. Using `TestClient` as a context manager runs the lifespan (Part 72).

## 3.4 Checking the Production DB

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path

path = Path("/opt/ai-defense-manager/data/ai-defense.db")
conn = sqlite3.connect(
    f"{path.resolve().as_uri()}?mode=ro",
    uri=True,
    timeout=3,
)
conn.execute("PRAGMA query_only = ON")

tables = [
    row[0] for row in conn.execute(
        "SELECT name FROM sqlite_master "
        "WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
    )
]

print("===== READ-ONLY DATABASE STATUS =====")
for table in tables:
    count = conn.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
    print(f"{table}: {count} rows")

print(f"TOTAL_TABLES: {len(tables)}")
conn.close()
PY
```

| Table | Rows |
|---|---:|
| `analysis_runs` | 4 |
| `analysis_evidence` | 28 |
| `action_proposals` | 4 |
| `action_approvals` | 4 |
| `audit_logs` | 4 |
| `api_tokens` | 2 |
| `execution_records` | 0 |

All 7 tables were present, and the row counts showed nothing abnormal.

# Closing Notes

In Part 85 we reviewed all the tests and added `/ready`.

| Item | Result |
|---|---|
| All tests | 210 passed |
| `/health` | whether it is alive (unchanged) |
| `/ready` | checks the DB read-only (`200`, `503`) |
| Production DB | all 7 tables are present |
| Production service | not restarted (`/ready` is not yet in the running process) |

In the next part, Part 86, we build a mechanism to monitor Ollama and the Wazuh Relay.
