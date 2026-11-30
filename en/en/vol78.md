---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 78: Approval Integration Tests and the Execution Gateway"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 78 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 77 we checked the approval API in isolation and made it possible to keep approval reasons. Here we do the following.

1. Confirm, in a way that fits how FastAPI 0.165.0 works, that the approval API routes are registered correctly
2. Add integration tests for the approval API that use a temporary SQLite and real token authentication
3. Confirm that approving and executing defensive actions are separate
4. Build the foundation for reserving an approved proposal for execution exactly once and recording the result (the execution gateway)
5. Add the execution record table `execution_records` to the production DB

The production service is still not restarted. Actual defensive actions such as firewall operations are not built.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

> **Caution:** The DB is `ai-defense:ai-defense`, `0600`, and `analysis_history.py` cannot be read by `aidefense` either. Running as `aidefense` wrongly shows things like "no backup". Run as root.

# Chapter 1: Checking the Approval API Routes

## 1.1 The Running Process

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. SYSTEMD UNIT (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ExecStart -p ActiveState -p SubState -p NRestarts

echo
echo "===== 2. RUNNING PROCESS DETAILS ====="
PID=$(systemctl show ai-defense-manager.service -p MainPID --value)
if [ "$PID" -gt 0 ] 2>/dev/null && [ -d "/proc/$PID" ]; then
  ps -p "$PID" -o pid=,ppid=,user=,lstart=,comm=
  printf 'CMDLINE='
  tr '\0' ' ' < "/proc/$PID/cmdline"
  printf '\n'
  printf 'CWD='
  readlink "/proc/$PID/cwd"
else
  echo "MAIN_PROCESS_NOT_FOUND"
fi

echo
echo "===== 3. APPROVAL SOURCE METADATA ====="
stat -c '%n | mtime=%y | size=%s' \
  app/api/approvals.py \
  app/services/action_approval.py \
  app/services/analysis_history.py

echo
echo "===== 4. LIVE OPENAPI ROUTE CHECK ====="
./venv/bin/python - <<'PY'
import json
import urllib.error
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"
try:
    with urllib.request.urlopen(url, timeout=5) as response:
        spec = json.load(response)
    paths = spec.get("paths", {})
    approval_paths = {
        path: sorted(method.upper() for method in methods)
        for path, methods in paths.items()
        if path.startswith("/api/v1/approvals")
    }
    print("OPENAPI_HTTP=200")
    if approval_paths:
        for path, methods in sorted(approval_paths.items()):
            print(f"ROUTE={path} METHODS={','.join(methods)}")
    else:
        print("APPROVAL_ROUTES=NOT_EXPOSED")
except urllib.error.HTTPError as exc:
    print(f"OPENAPI_HTTP={exc.code}")
except Exception as exc:
    print(f"OPENAPI_CHECK_ERROR={type(exc).__name__}")
PY

echo
echo "===== 5. LIVE APPROVAL REQUEST SCHEMA ====="
./venv/bin/python - <<'PY'
import json
import urllib.request

try:
    with urllib.request.urlopen(
        "http://127.0.0.1:8000/openapi.json", timeout=5
    ) as response:
        spec = json.load(response)

    for path in (
        "/api/v1/approvals/{proposal_id}/approve",
        "/api/v1/approvals/{proposal_id}/reject",
    ):
        operation = spec.get("paths", {}).get(path, {}).get("post")
        if not operation:
            print(f"{path}: NOT_REGISTERED")
            continue
        body = operation.get("requestBody", {})
        content = body.get("content", {})
        schema = content.get("application/json", {}).get("schema")
        print(f"{path}: REQUEST_BODY={'YES' if schema else 'NO'}")
        if schema:
            print("REQUEST_SCHEMA=" + json.dumps(schema, ensure_ascii=True))
except Exception as exc:
    print(f"SCHEMA_CHECK_ERROR={type(exc).__name__}")
PY
```

The running process is still as started at 21:03 on November 24, before the code changes for the approval API (November 27).

## 1.2 Route Registration

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. FASTAPI ROUTE MATCH TEST ====="
./venv/bin/python - <<'PY'
from uuid import uuid4
from starlette.routing import Match
from app.main import app

paths = [
    f"/api/v1/approvals/{uuid4()}/approve",
    f"/api/v1/approvals/{uuid4()}/reject",
]

for path in paths:
    scope = {
        "type": "http",
        "http_version": "1.1",
        "method": "POST",
        "scheme": "http",
        "path": path,
        "raw_path": path.encode(),
        "root_path": "",
        "query_string": b"",
        "headers": [],
        "server": ("127.0.0.1", 8000),
        "client": ("127.0.0.1", 12345),
    }

    matches = []
    for route in app.router.routes:
        match, child_scope = route.matches(scope)
        if match != Match.NONE:
            matches.append({
                "type": type(route).__name__,
                "match": match.name,
                "path": child_scope.get("path"),
                "endpoint": getattr(
                    child_scope.get("endpoint"), "__name__", None
                ),
            })

    print(f"PATH={path}")
    print(f"MATCHES={matches}")
    if not matches:
        raise SystemExit("ROUTE_MATCH=FAIL")

print("ROUTE_MATCH=PASS")
PY

echo
echo "===== 2. FASTAPI VERSION ====="
./venv/bin/python -c 'import fastapi; print("FASTAPI_VERSION=" + fastapi.__version__)'

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

With `ROUTE_MATCH=PASS`, FastAPI 0.165.0's `_IncludedRouter` recognized both the approve and reject POST paths as `FULL`. Simply listing `app.routes` does not show the routes inside `_IncludedRouter` (as in Parts 57 and 72).

## 1.3 Whether Code Is Applied Automatically

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. SYSTEMD UNIT DEFINITION ====="
systemctl cat ai-defense-manager.service

echo
echo "===== 2. SERVICE PROCESS CONFIGURATION ====="
systemctl show ai-defense-manager.service \
  -p Type -p MainPID -p ExecStart -p ExecReload \
  -p KillSignal -p Restart -p TimeoutStopUSec \
  -p ActiveState -p SubState -p NRestarts

echo
echo "===== 3. PROCESS TREE ====="
ps -eo pid,ppid,user,stat,lstart,comm,args \
  | grep -E '[u]vicorn|[p]ython.*app.main|[a]i-defense-manager'

echo
echo "===== 4. UVICORN RELOAD AND WORKER OPTIONS ====="
./venv/bin/python - <<'PY'
import inspect
from uvicorn import Config

print("UVICORN_CONFIG_SOURCE=", inspect.getfile(Config))
print("RELOAD_DEFAULT=", inspect.signature(Config).parameters["reload"].default)
print("WORKERS_DEFAULT=", inspect.signature(Config).parameters["workers"].default)
PY

echo
echo "===== 5. RELEVANT SOURCE CONFIGURATION ====="
grep -RInE --include='*.py' \
  'uvicorn\.run|reload[[:space:]]*=|workers[[:space:]]*=|watchfiles|WatchFiles' \
  app 2>/dev/null || true

echo
echo "===== 6. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

Uvicorn is started without `--reload` and without specifying workers (a single process), and systemd has no `ExecReload`. `Restart=on-failure` is a setting for restarting when it ends abnormally. Changing the source is not reflected in the running process.

# Chapter 2: Integration Tests for the Approval API

## 2.1 How the Tests Are Isolated

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. DATABASE PATH CONFIGURATION ====="
grep -nE 'DB_PATH|def initialize_database|def _connection|CREATE TABLE.*(action_proposals|action_approvals|audit_logs)' \
  app/services/analysis_history.py app/services/api_tokens.py

echo
echo "===== 2. APPROVAL SERVICE TEST ISOLATION ====="
grep -nE -C 3 \
  'TemporaryDirectory|:memory:|_connection|DB_PATH|initialize_database|decide_action|reason' \
  tests/test_action_approval.py

echo
echo "===== 3. TOKEN AUTH TEST ISOLATION ====="
grep -nE -C 3 \
  'TemporaryDirectory|:memory:|DB_PATH|verify_token|require_scope|patch' \
  tests/test_api_tokens.py tests/test_security_analysis_api.py

echo
echo "===== 4. AUTH DEPENDENCY IMPLEMENTATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 5. DATABASE INITIALIZATION ENTRY POINTS ====="
grep -RInE --include='*.py' \
  'initialize_database\\(|initialize_api_token_store\\(|lifespan|DB_PATH[[:space:]]*=' \
  app tests

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. TEMPORARY DATABASE SCHEMA SOURCE ====="
sed -n '35,145p' app/services/analysis_history.py

echo
echo "===== 2. TOKEN ISSUE API SOURCE ====="
grep -nE '^def (issue_token|verify_token|initialize_api_token_store)|^ALLOWED_SCOPES' \
  app/services/api_tokens.py
sed -n '35,155p' app/services/api_tokens.py

echo
echo "===== 3. APPROVAL SERVICE DATABASE OPERATIONS ====="
sed -n '1,240p' app/services/action_approval.py

echo
echo "===== 4. APPROVAL TEST HTTP CLIENT SETUP ====="
sed -n '160,225p' tests/test_action_approval.py

echo
echo "===== 5. DATABASE INITIALIZATION REFERENCES ====="
grep -RInE --include='*.py' \
  'initialize_database|initialize_api_token_store|DB_PATH' app tests

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

The existing tests are independent of the production DB, but the HTTP tests replace `decide_action` with a stand-in, so the path from the HTTP request to the actual record in SQLite had not been checked end to end.

Note that `api_tokens.py` holds its own `DB_PATH`, separate from `analysis_history.DB_PATH`, as of when it is loaded. In the tests, the DB paths of both modules are replaced with the same temporary DB.

## 2.2 Adding Integration Tests

We create only the new `tests/test_approval_integration.py`. There is no connection to the production DB, production tokens or the running service.

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. CREATE ISOLATED APPROVAL INTEGRATION TEST ====="
cat > tests/test_approval_integration.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services import analysis_history, api_tokens


class TestApprovalIntegration(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp_dir = tempfile.TemporaryDirectory(
            prefix="approval-integration-"
        )
        cls.db_path = Path(cls.temp_dir.name) / "isolated.db"

        cls.history_patch = patch.object(
            analysis_history, "DB_PATH", cls.db_path
        )
        cls.token_patch = patch.object(
            api_tokens, "DB_PATH", cls.db_path
        )
        cls.history_patch.start()
        cls.token_patch.start()

        conn = sqlite3.connect(cls.db_path)
        try:
            conn.executescript("""
                CREATE TABLE action_proposals (
                    proposal_id TEXT PRIMARY KEY,
                    status TEXT NOT NULL
                );

                CREATE TABLE action_approvals (
                    proposal_id TEXT PRIMARY KEY,
                    decision TEXT NOT NULL,
                    decided_by TEXT,
                    decided_at TEXT
                );

                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL,
                    reason TEXT
                );
            """)
            conn.commit()
        finally:
            conn.close()

        api_tokens.initialize_api_token_store()

        cls.approve_token_id, cls.approve_token = api_tokens.issue_token(
            "isolated-approval-test",
            {"approve"},
            1,
        )
        cls.read_token_id, cls.read_token = api_tokens.issue_token(
            "isolated-read-test",
            {"read"},
            1,
        )

        # Do not use a TestClient context manager: that would start lifespan.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()
        cls.token_patch.stop()
        cls.history_patch.stop()
        cls.temp_dir.cleanup()

    def setUp(self):
        self.proposal_id = str(uuid4())
        conn = sqlite3.connect(self.db_path)
        try:
            conn.execute(
                "INSERT INTO action_proposals VALUES (?, 'pending')",
                (self.proposal_id,),
            )
            conn.execute(
                "INSERT INTO action_approvals "
                "(proposal_id, decision) VALUES (?, 'pending')",
                (self.proposal_id,),
            )
            conn.commit()
        finally:
            conn.close()

    def post(self, decision="approve", token=None, reason_marker=True,
             reason=None):
        headers = {}
        if token is not None:
            headers["Authorization"] = f"Bearer {token}"

        kwargs = {"headers": headers}
        if reason_marker:
            kwargs["json"] = {"reason": reason} if reason is not None else {}

        return self.client.post(
            f"/api/v1/approvals/{self.proposal_id}/{decision}",
            **kwargs,
        )

    def test_real_token_approval_reason_audit_and_duplicate_conflict(self):
        reason = (
            "Reviewed; password=top-secret; "
            "contact user@example.com; IP 8.8.8.8"
        )
        response = self.post(
            token=self.approve_token,
            reason=reason,
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "approved")
        self.assertEqual(
            response.json()["decided_by"], self.approve_token_id
        )

        conn = sqlite3.connect(self.db_path)
        try:
            proposal = conn.execute(
                "SELECT status FROM action_proposals WHERE proposal_id=?",
                (self.proposal_id,),
            ).fetchone()
            approval = conn.execute(
                "SELECT decision, decided_by, decided_at "
                "FROM action_approvals WHERE proposal_id=?",
                (self.proposal_id,),
            ).fetchone()
            audit = conn.execute(
                "SELECT actor, action, target_type, target_id, reason "
                "FROM audit_logs WHERE target_id=?",
                (self.proposal_id,),
            ).fetchone()
        finally:
            conn.close()

        self.assertEqual(proposal, ("approved",))
        self.assertEqual(approval[0], "approved")
        self.assertEqual(approval[1], self.approve_token_id)
        self.assertTrue(approval[2])
        self.assertEqual(audit[0], self.approve_token_id)
        self.assertEqual(audit[1], "action_approved")
        self.assertEqual(audit[2], "action_proposal")
        self.assertEqual(audit[3], self.proposal_id)

        safe_reason = audit[4]
        self.assertNotIn("top-secret", safe_reason)
        self.assertNotIn("user@example.com", safe_reason)
        self.assertNotIn("8.8.8.8", safe_reason)
        self.assertIn("[REDACTED_SECRET]", safe_reason)
        self.assertIn("[REDACTED_EMAIL]", safe_reason)
        self.assertIn("[REDACTED_IP]", safe_reason)

        duplicate = self.post(token=self.approve_token)
        self.assertEqual(duplicate.status_code, 409)

    def test_rejection_without_reason_is_supported(self):
        response = self.post(
            decision="reject",
            token=self.approve_token,
            reason_marker=False,
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "rejected")

        conn = sqlite3.connect(self.db_path)
        try:
            row = conn.execute(
                "SELECT p.status, a.decision, l.action, l.reason "
                "FROM action_proposals p "
                "JOIN action_approvals a USING(proposal_id) "
                "JOIN audit_logs l ON l.target_id=p.proposal_id "
                "WHERE p.proposal_id=?",
                (self.proposal_id,),
            ).fetchone()
        finally:
            conn.close()

        self.assertEqual(row, ("rejected", "rejected", "action_rejected", None))

    def test_read_only_token_cannot_approve(self):
        response = self.post(token=self.read_token)
        self.assertEqual(response.status_code, 403)

    def test_missing_token_is_rejected(self):
        response = self.post(token=None)
        self.assertEqual(response.status_code, 401)

    def test_blank_reason_is_rejected_without_database_change(self):
        response = self.post(
            token=self.approve_token,
            reason="   ",
        )
        self.assertEqual(response.status_code, 422)

        conn = sqlite3.connect(self.db_path)
        try:
            status = conn.execute(
                "SELECT status FROM action_proposals WHERE proposal_id=?",
                (self.proposal_id,),
            ).fetchone()[0]
            audit_count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs WHERE target_id=?",
                (self.proposal_id,),
            ).fetchone()[0]
        finally:
            conn.close()

        self.assertEqual(status, "pending")
        self.assertEqual(audit_count, 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
PY

chmod 0644 tests/test_approval_integration.py

echo
echo "===== 2. RUN ISOLATED INTEGRATION TESTS ====="
PYTHONDONTWRITEBYTECODE=1 \
PYTHONPATH=/opt/ai-defense-manager \
./venv/bin/python -m unittest \
  tests.test_approval_integration -v

echo
echo "===== 3. TEST FILE METADATA ====="
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes' \
  tests/test_approval_integration.py

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

| Test | Result |
|---|---|
| Approval with a real token | passed |
| Masking the reason and saving it in the audit log | passed |
| Rejecting a double approval of the same proposal (`409`) | passed |
| Rejection without a reason | passed |
| Rejecting a `read`-only token (`403`) | passed |

## 2.3 All Tests

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. FULL TEST SUITE ====="
PYTHONDONTWRITEBYTECODE=1 \
PYTHONPATH=/opt/ai-defense-manager \
./venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== 2. TEST FILE COUNT ====="
find tests -maxdepth 1 -type f -name 'test_*.py' | wc -l

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

In 13 test files, **all 116 tests passed**.

## 2.4 Final Checks Before Deployment

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. APPROVAL ROUTER SOURCE CHECK ====="
grep -nE 'APIRouter|@router.post|require_scope|approve|reject' \
  app/api/approvals.py

echo
echo "===== 2. ROUTER REGISTRATION ====="
grep -nE 'approvals_router|include_router' app/main.py

echo
echo "===== 3. IN-MEMORY PYTHON SYNTAX CHECK ====="
./venv/bin/python - <<'PY'
from pathlib import Path

files = [
    "app/main.py",
    "app/api/approvals.py",
    "app/services/action_approval.py",
    "app/services/analysis_history.py",
    "app/services/api_tokens.py",
]

for name in files:
    path = Path(name)
    compile(path.read_text(), str(path), "exec")
    print(f"SYNTAX_PASS={name}")
print("SYNTAX_RESULT=PASS")
PY

echo
echo "===== 4. APPROVAL TOKEN FILE METADATA ONLY ====="
TOKEN_FILE=/root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt
if [ -f "$TOKEN_FILE" ]; then
    stat -c 'OWNER=%U:%G MODE=%a SIZE=%s bytes TYPE=%F' "$TOKEN_FILE"
    if [ "$(stat -c '%a' "$TOKEN_FILE")" = "600" ] &&
       [ "$(stat -c '%U:%G' "$TOKEN_FILE")" = "root:root" ]; then
        echo "TOKEN_FILE_PERMISSIONS=PASS"
    else
        echo "TOKEN_FILE_PERMISSIONS=CHECK_REQUIRED"
    fi
else
    echo "TOKEN_FILE=MISSING"
fi

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts -p ExecMainStartTimestamp

echo
echo "===== 6. API LISTENER ====="
ss -lntp '( sport = :8000 )' | sed -E 's/(users:\(\("python3",pid=)[0-9]+/\1[PID]/g'
```

The approval API's POST routes, the requirement for the `approve` scope, the registration in `main.py`, the syntax of the five related files, the permissions of the approval-only token file, listening on `127.0.0.1:8000`, and the service state **all passed**.

# Chapter 3: The Execution Gateway

## 3.1 Whether Approval and Execution Are Separate

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. APPROVAL SERVICE CALL SITES ====="
grep -RInE --include='*.py' \
  'decide_action|approve_action|reject_action' \
  app/api app/services app/agents || true

echo
echo "===== 2. DEFENSIVE ACTION EXECUTION REFERENCES ====="
grep -RInE --include='*.py' \
  'TEMPORARY_BLOCK_IP|iptables|ip6tables|nftables|firewall-cmd|subprocess\.(run|Popen|call)|os\.system|create_subprocess' \
  app/api app/services app/agents || true

echo
echo "===== 3. APPROVAL ROUTER IMPLEMENTATION ====="
sed -n '1,150p' app/api/approvals.py

echo
echo "===== 4. APPROVAL SERVICE IMPLEMENTATION ====="
sed -n '1,180p' app/services/action_approval.py

echo
echo "===== 5. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

**Approval processing and execution of defensive actions were separate.** `approvals.py` only calls `decide_action()`, and `action_approval.py` does just three things: update the proposal's state, update the approval record, and record the audit log in the same transaction. There is no processing that executes IP blocking or the like.

## 3.2 How the Data Is Structured

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. ACTION PROPOSAL SCHEMA ====="
sed -n '1,240p' app/schemas/action.py

echo
echo "===== 2. ANALYSIS PROPOSAL SCHEMA ====="
sed -n '1,240p' app/schemas/analysis_proposal.py

echo
echo "===== 3. DEFENSE POLICY ====="
sed -n '1,260p' app/agents/defense_policy.py

echo
echo "===== 4. ACTION DATABASE SCHEMA DEFINITIONS ====="
grep -n -A55 -B8 -E \
  'CREATE TABLE IF NOT EXISTS (action_proposals|action_approvals|audit_logs)' \
  app/services/analysis_history.py

echo
echo "===== 5. ACTION PROPOSAL WRITE AND READ CALL SITES ====="
grep -RInE --include='*.py' \
  'action_proposals|action_approvals|ActionProposal|source_analysis_id' \
  app/api app/services app/agents

echo
echo "===== 6. EXECUTION STATE / IDEMPOTENCY REFERENCES ====="
grep -RInE --include='*.py' \
  'execution_status|executed_at|execution_id|idempotency|retry_count|revoked|cancelled|execution_result' \
  app

echo
echo "===== 7. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

> **Run on: VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. ANALYSIS HISTORY: PROPOSAL PERSISTENCE ====="
sed -n '120,275p' app/services/analysis_history.py

echo
echo "===== 2. APPROVAL TESTS: DATABASE FIXTURES ====="
grep -n -A35 -B10 -E \
  'action_proposals|action_approvals|proposal_id|run_id' \
  tests/test_action_approval.py

echo
echo "===== 3. HISTORY POLICY TESTS: ACTION PERSISTENCE ====="
sed -n '1,260p' tests/test_analysis_history_policy.py

echo
echo "===== 4. ACTION SCHEMA AND MIGRATION REFERENCES ====="
grep -RInE --include='*.py' \
  'ALTER TABLE|CREATE TABLE.*action_|proposal_id|approval_id|run_id' \
  app

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
```

For each analysis, `save_analysis()` creates `analysis_runs` (the analysis result), `action_proposals` (proposal ID, target IP, TTL, state), `action_approvals` (approve or reject, approver, time) and `audit_logs` (the history of approvals and rejections). There are no columns or tables that manage the execution state.

## 3.3 Design

The execution state is managed as follows.

| Execution state | Meaning |
|---|---|
| `claimed` | the right to execute has been reserved |
| `executing` | being executed |
| `succeeded` | succeeded |
| `failed` | failed |

When reserving, always check the following.

- Both the approval record and the proposal record are `approved`
- A double reservation of the same proposal is prevented by a DB unique constraint and a transaction
- For IP blocking proposals, the global IP and TTL are checked again at reservation time
- The executor is checked to match and recorded in the audit

The gateway receives the DB connection as an argument and does not connect to the production DB on its own. At this stage, it does not connect to external commands, Wazuh or the firewall.

## 3.4 Building and Testing It

We create only two files: the new `app/services/execution_gateway.py` and `tests/test_execution_gateway.py`.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

cat > app/services/execution_gateway.py <<'PY'
"""Approval-gated execution state management.

This module never performs external defensive actions. Callers must supply
an explicit SQLite connection; no production database is opened implicitly.
"""

import sqlite3
from datetime import datetime, timezone
from ipaddress import ip_address
from uuid import UUID, uuid4


EXECUTION_SCHEMA = """
CREATE TABLE IF NOT EXISTS execution_records (
    execution_id TEXT PRIMARY KEY,
    proposal_id TEXT NOT NULL UNIQUE,
    executor_id TEXT NOT NULL,
    action_type TEXT NOT NULL,
    target_ip TEXT,
    ttl_seconds INTEGER,
    status TEXT NOT NULL CHECK (
        status IN ('claimed', 'executing', 'succeeded', 'failed')
    ),
    claimed_at TEXT NOT NULL,
    started_at TEXT,
    completed_at TEXT,
    FOREIGN KEY (proposal_id) REFERENCES action_proposals(proposal_id)
);
"""


class ExecutionGatewayError(RuntimeError):
    pass


class ProposalNotApprovedError(ExecutionGatewayError):
    pass


class ExecutionConflictError(ExecutionGatewayError):
    pass


class ExecutionIntegrityError(ExecutionGatewayError):
    pass


def initialize_execution_schema(conn: sqlite3.Connection) -> None:
    """Create the execution table on the explicitly supplied database."""
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript(EXECUTION_SCHEMA)


def _validate_uuid(value: str, field: str) -> str:
    try:
        return str(UUID(str(value)))
    except (ValueError, TypeError, AttributeError) as exc:
        raise ValueError(f"{field} must be a valid UUID") from exc


def _validate_executor(executor_id: str) -> str:
    if not isinstance(executor_id, str):
        raise ValueError("executor_id must be a string")
    value = executor_id.strip()
    if not value or len(value) > 128:
        raise ValueError("executor_id must contain 1 to 128 characters")
    if any(ord(char) < 32 or ord(char) == 127 for char in value):
        raise ValueError("executor_id contains control characters")
    return value


def _validate_action(row: sqlite3.Row) -> None:
    action_type = row["action_type"]
    target_ip = row["target_ip"]
    ttl_seconds = row["ttl_seconds"]

    if action_type not in {"notify", "collect_evidence", "temporary_block_ip"}:
        raise ExecutionIntegrityError("Unsupported action type")

    if row["requires_human_approval"] != 1:
        raise ExecutionIntegrityError("Human approval is not enforced")

    if action_type == "temporary_block_ip":
        if not isinstance(target_ip, str):
            raise ExecutionIntegrityError("IP blocking requires a target IP")
        try:
            parsed_ip = ip_address(target_ip)
        except ValueError as exc:
            raise ExecutionIntegrityError("Invalid target IP") from exc
        if not parsed_ip.is_global:
            raise ExecutionIntegrityError("Target IP must be globally routable")
        if isinstance(ttl_seconds, bool) or not isinstance(ttl_seconds, int):
            raise ExecutionIntegrityError("IP blocking requires an integer TTL")
        if not 1 <= ttl_seconds <= 900:
            raise ExecutionIntegrityError("TTL must be between 1 and 900 seconds")
    elif target_ip is not None or ttl_seconds is not None:
        raise ExecutionIntegrityError(
            "Non-blocking actions cannot contain IP or TTL metadata"
        )


def _audit(
    conn: sqlite3.Connection,
    actor: str,
    action: str,
    execution_id: str,
) -> None:
    conn.execute(
        """
        INSERT INTO audit_logs (
            occurred_at, actor, action, target_type, target_id
        ) VALUES (?, ?, ?, 'execution', ?)
        """,
        (
            datetime.now(timezone.utc).isoformat(),
            actor,
            action,
            execution_id,
        ),
    )


def claim_execution(
    conn: sqlite3.Connection,
    proposal_id: str,
    executor_id: str,
) -> dict:
    """Atomically claim one approved proposal; performs no external action."""
    proposal_id = _validate_uuid(proposal_id, "proposal_id")
    executor_id = _validate_executor(executor_id)

    try:
        conn.execute("BEGIN IMMEDIATE")

        row = conn.execute(
            """
            SELECT p.proposal_id, p.status, p.action_type, p.target_ip,
                   p.ttl_seconds, p.requires_human_approval, a.decision
            FROM action_proposals AS p
            JOIN action_approvals AS a ON a.proposal_id = p.proposal_id
            WHERE p.proposal_id = ?
            """,
            (proposal_id,),
        ).fetchone()

        if row is None:
            raise ProposalNotApprovedError("Proposal or approval record not found")

        if row["status"] != "approved" or row["decision"] != "approved":
            raise ProposalNotApprovedError(
                "Both proposal and approval must be approved"
            )

        _validate_action(row)

        existing = conn.execute(
            "SELECT execution_id, status FROM execution_records WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()
        if existing is not None:
            raise ExecutionConflictError(
                f"Proposal already claimed with status {existing['status']}"
            )

        execution_id = str(uuid4())
        claimed_at = datetime.now(timezone.utc).isoformat()

        conn.execute(
            """
            INSERT INTO execution_records (
                execution_id, proposal_id, executor_id, action_type,
                target_ip, ttl_seconds, status, claimed_at
            ) VALUES (?, ?, ?, ?, ?, ?, 'claimed', ?)
            """,
            (
                execution_id,
                proposal_id,
                executor_id,
                row["action_type"],
                row["target_ip"],
                row["ttl_seconds"],
                claimed_at,
            ),
        )
        _audit(conn, executor_id, "execution_claimed", execution_id)
        conn.commit()

        return {
            "execution_id": execution_id,
            "proposal_id": proposal_id,
            "executor_id": executor_id,
            "action_type": row["action_type"],
            "status": "claimed",
            "claimed_at": claimed_at,
        }

    except (ProposalNotApprovedError, ExecutionConflictError,
            ExecutionIntegrityError, ValueError):
        conn.rollback()
        raise
    except sqlite3.IntegrityError as exc:
        conn.rollback()
        raise ExecutionConflictError("Execution claim conflicts with existing state") from exc
    except Exception:
        conn.rollback()
        raise


def start_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
) -> dict:
    """Move a claimed record to executing; does not run an action."""
    execution_id = _validate_uuid(execution_id, "execution_id")
    executor_id = _validate_executor(executor_id)

    try:
        conn.execute("BEGIN IMMEDIATE")
        row = conn.execute(
            """
            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError("Execution record not found")
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")

        started_at = datetime.now(timezone.utc).isoformat()
        updated = conn.execute(
            """
            UPDATE execution_records
            SET status = 'executing', started_at = ?
            WHERE execution_id = ? AND status = 'claimed'
            """,
            (started_at, execution_id),
        )
        if updated.rowcount != 1:
            raise ExecutionConflictError("Execution state changed concurrently")

        _audit(conn, executor_id, "execution_started", execution_id)
        conn.commit()
        return {"execution_id": execution_id, "status": "executing",
                "started_at": started_at}

    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise


def finish_execution(
    conn: sqlite3.Connection,
    execution_id: str,
    executor_id: str,
    succeeded: bool,
) -> dict:
    """Record an executor-reported outcome; does not verify external effects."""
    execution_id = _validate_uuid(execution_id, "execution_id")
    executor_id = _validate_executor(executor_id)
    if not isinstance(succeeded, bool):
        raise ValueError("succeeded must be a boolean")

    try:
        conn.execute("BEGIN IMMEDIATE")
        row = conn.execute(
            """
            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError("Execution record not found")
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "executing":
            raise ExecutionConflictError("Execution is not in executing state")

        status = "succeeded" if succeeded else "failed"
        completed_at = datetime.now(timezone.utc).isoformat()
        updated = conn.execute(
            """
            UPDATE execution_records
            SET status = ?, completed_at = ?
            WHERE execution_id = ? AND status = 'executing'
            """,
            (status, completed_at, execution_id),
        )
        if updated.rowcount != 1:
            raise ExecutionConflictError("Execution state changed concurrently")

        _audit(conn, executor_id, f"execution_{status}", execution_id)
        conn.commit()
        return {"execution_id": execution_id, "status": status,
                "completed_at": completed_at}

    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise
PY

cat > tests/test_execution_gateway.py <<'PY'
import sqlite3
import unittest
from uuid import uuid4

from app.services.execution_gateway import (
    EXECUTION_SCHEMA,
    ExecutionConflictError,
    ExecutionIntegrityError,
    ProposalNotApprovedError,
    claim_execution,
    finish_execution,
    initialize_execution_schema,
    start_execution,
)


class TestExecutionGateway(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                requires_human_approval INTEGER NOT NULL
            );
            CREATE TABLE action_approvals (
                approval_id TEXT PRIMARY KEY,
                proposal_id TEXT NOT NULL UNIQUE,
                decision TEXT NOT NULL
            );
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL
            );
        """)
        initialize_execution_schema(self.conn)
        self.proposal_id = str(uuid4())

    def tearDown(self):
        self.conn.close()

    def add_proposal(
        self,
        status="approved",
        decision="approved",
        action_type="temporary_block_ip",
        target_ip="8.8.8.8",
        ttl_seconds=300,
        requires_human_approval=1,
    ):
        self.conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, status, action_type, target_ip,
                ttl_seconds, requires_human_approval
            ) VALUES (?, ?, ?, ?, ?, ?)
            """,
            (self.proposal_id, status, action_type, target_ip,
             ttl_seconds, requires_human_approval),
        )
        self.conn.execute(
            """
            INSERT INTO action_approvals (approval_id, proposal_id, decision)
            VALUES (?, ?, ?)
            """,
            (str(uuid4()), self.proposal_id, decision),
        )
        self.conn.commit()

    def claim(self):
        return claim_execution(self.conn, self.proposal_id, "test-executor")

    def test_claim_requires_both_records_approved(self):
        self.add_proposal(status="pending", decision="approved")
        with self.assertRaises(ProposalNotApprovedError):
            self.claim()
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            0,
        )

    def test_claim_rejects_pending_approval(self):
        self.add_proposal(status="approved", decision="pending")
        with self.assertRaises(ProposalNotApprovedError):
            self.claim()

    def test_claim_creates_one_execution_record_and_audit(self):
        self.add_proposal()
        result = self.claim()
        self.assertEqual(result["status"], "claimed")
        row = self.conn.execute(
            "SELECT * FROM execution_records"
        ).fetchone()
        self.assertEqual(row["proposal_id"], self.proposal_id)
        self.assertEqual(row["target_ip"], "8.8.8.8")
        self.assertEqual(row["ttl_seconds"], 300)
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_duplicate_claim_is_rejected(self):
        self.add_proposal()
        self.claim()
        with self.assertRaises(ExecutionConflictError):
            self.claim()
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            1,
        )

    def test_private_target_ip_is_rejected(self):
        self.add_proposal(target_ip="192.168.1.10")
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM execution_records").fetchone()[0],
            0,
        )

    def test_invalid_ttl_is_rejected(self):
        self.add_proposal(ttl_seconds=901)
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()

    def test_human_approval_flag_is_mandatory(self):
        self.add_proposal(requires_human_approval=0)
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()

    def test_non_block_action_rejects_ip_metadata(self):
        self.add_proposal(
            action_type="notify",
            target_ip="8.8.8.8",
            ttl_seconds=300,
        )
        with self.assertRaises(ExecutionIntegrityError):
            self.claim()

    def test_successful_state_transitions(self):
        self.add_proposal()
        claimed = self.claim()
        started = start_execution(
            self.conn, claimed["execution_id"], "test-executor"
        )
        finished = finish_execution(
            self.conn, claimed["execution_id"], "test-executor", True
        )
        self.assertEqual(started["status"], "executing")
        self.assertEqual(finished["status"], "succeeded")
        self.assertEqual(
            self.conn.execute(
                "SELECT status FROM execution_records"
            ).fetchone()["status"],
            "succeeded",
        )
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            3,
        )

    def test_failed_outcome_is_recorded(self):
        self.add_proposal()
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], "test-executor")
        result = finish_execution(
            self.conn, claimed["execution_id"], "test-executor", False
        )
        self.assertEqual(result["status"], "failed")

    def test_cannot_finish_before_start(self):
        self.add_proposal()
        claimed = self.claim()
        with self.assertRaises(ExecutionConflictError):
            finish_execution(
                self.conn, claimed["execution_id"], "test-executor", True
            )

    def test_cannot_start_twice(self):
        self.add_proposal()
        claimed = self.claim()
        start_execution(self.conn, claimed["execution_id"], "test-executor")
        with self.assertRaises(ExecutionConflictError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")

    def test_executor_identity_is_bound_to_claim(self):
        self.add_proposal()
        claimed = self.claim()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(
                self.conn, claimed["execution_id"], "different-executor"
            )

    def test_invalid_uuid_is_rejected(self):
        with self.assertRaises(ValueError):
            claim_execution(self.conn, "not-a-uuid", "test-executor")

    def test_execution_schema_is_idempotent(self):
        initialize_execution_schema(self.conn)
        self.assertIsNotNone(
            self.conn.execute(
                "SELECT name FROM sqlite_master WHERE name='execution_records'"
            ).fetchone()
        )


if __name__ == "__main__":
    unittest.main()
PY

echo "===== 1. SYNTAX CHECK ====="
venv/bin/python -m py_compile \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py
echo "COMPILE_EXIT=$?"

echo
echo "===== 2. TARGETED ISOLATED TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_execution_gateway -v
echo "TEST_EXIT=$?"

echo
echo "===== 3. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py
sha256sum \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

The syntax check and all 15 tests on a temporary DB passed.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
TEST_EXIT=$?
echo "FULL_TEST_EXIT=$TEST_EXIT"

echo
echo "===== 2. EXECUTION GATEWAY SOURCE CHECK ====="
grep -nE \
  'def (claim_execution|start_execution|finish_execution)|BEGIN IMMEDIATE|UNIQUE|temporary_block_ip|requires_human_approval' \
  app/services/execution_gateway.py

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState

exit "$TEST_EXIT"
```

All tests: **all 131 passed**, with no effect on the approval API, token management, the Wazuh integration or the analysis processing.

# Chapter 4: Adding the Execution Record Table to the Production DB

## 4.1 The Current DB

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE / BACKUP METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  /opt/ai-defense-manager/data/ai-defense.db \
  /root/ai-defense-manager-backups/ai-defense-pre-audit-reason-20261127.db

echo
echo "===== 2. READ-ONLY SCHEMA ====="
python3 - <<'PY'
import sqlite3

p = "/opt/ai-defense-manager/data/ai-defense.db"
c = sqlite3.connect("file:" + p + "?mode=ro", uri=True)
for table in ("analysis_runs", "action_proposals", "action_approvals",
              "audit_logs", "execution_records"):
    rows = c.execute(f'PRAGMA table_info("{table}")').fetchall()
    print(f"{table}: " + (
        ", ".join(f"{r[1]}:{r[2]}" for r in rows) if rows else "ABSENT"
    ))
c.close()
PY

echo
echo "===== 3. INITIALIZATION SOURCE ====="
grep -n -A30 -B5 -E \
  'def initialize_database|CREATE TABLE IF NOT EXISTS action_proposals|ALTER TABLE audit_logs|execution_records' \
  app/services/analysis_history.py

echo
echo "===== 4. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

`action_proposals` and `action_approvals` exist, `audit_logs.reason` has been applied, and `execution_records` did not exist yet. The backup from Part 77 was taken before the `reason` column was added, so it is not used as the backup before this migration.

## 4.2 Taking a Backup and Adding the Table

We take and check a new backup, then create only `execution_records`, exactly as defined in `execution_gateway.py`. Existing records, approval states, API tokens, code and systemd are not changed.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. BACKUP AND VERIFY ====="
python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

source = Path("/opt/ai-defense-manager/data/ai-defense.db")
backup = Path(
    "/root/ai-defense-manager-backups/"
    "ai-defense-pre-execution-records-20261127.db"
)

if not source.is_file():
    raise SystemExit("ABORT: production database missing")
if backup.exists():
    raise SystemExit("ABORT: backup destination already exists")

os.umask(0o077)
backup.parent.mkdir(mode=0o700, parents=True, exist_ok=True)

src = sqlite3.connect(f"file:{source}?mode=ro", uri=True)
dst = sqlite3.connect(str(backup))
try:
    src.backup(dst)
    result = dst.execute("PRAGMA integrity_check").fetchone()[0]
    if result != "ok":
        raise RuntimeError("Backup integrity check failed")
finally:
    dst.close()
    src.close()

os.chmod(backup, 0o600)
print("BACKUP=SUCCESS")
print("BACKUP_INTEGRITY=PASS")
print(f"BACKUP_SIZE={backup.stat().st_size}")
PY

BACKUP_EXIT=$?
if [ "$BACKUP_EXIT" -ne 0 ]; then
  echo "MIGRATION=NOT_STARTED"
  exit "$BACKUP_EXIT"
fi

echo
echo "===== 2. CREATE EXECUTION TABLE ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
from app.services.execution_gateway import EXECUTION_SCHEMA

path = Path("/opt/ai-defense-manager/data/ai-defense.db")
conn = sqlite3.connect(path)
try:
    conn.execute("PRAGMA foreign_keys = ON")
    existing = conn.execute(
        "SELECT name FROM sqlite_master "
        "WHERE type='table' AND name='execution_records'"
    ).fetchone()
    if existing:
        raise RuntimeError("execution_records already exists; aborting")

    conn.execute("BEGIN IMMEDIATE")
    conn.execute(EXECUTION_SCHEMA)
    conn.commit()

    columns = conn.execute(
        'PRAGMA table_info("execution_records")'
    ).fetchall()
    if not columns:
        raise RuntimeError("Table creation verification failed")

    print("MIGRATION=APPLIED")
    print("COLUMNS=" + ",".join(row[1] for row in columns))
except Exception:
    conn.rollback()
    raise
finally:
    conn.close()
PY

MIGRATION_EXIT=$?
if [ "$MIGRATION_EXIT" -ne 0 ]; then
  echo "MIGRATION=FAILED"
  exit "$MIGRATION_EXIT"
fi

echo
echo "===== 3. READ-ONLY INTEGRITY AND SERVICE CHECK ====="
python3 - <<'PY'
import sqlite3

p = "/opt/ai-defense-manager/data/ai-defense.db"
c = sqlite3.connect("file:" + p + "?mode=ro", uri=True)
print("INTEGRITY_CHECK=" + c.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_CHECK=" + str(c.execute("PRAGMA foreign_key_check").fetchall()))
rows = c.execute('PRAGMA table_info("execution_records")').fetchall()
print("EXECUTION_RECORDS_COLUMNS=" + str(len(rows)))
c.close()
PY

systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

| Item | Result |
|---|---|
| Backup before the migration | created; integrity passed |
| `execution_records` | created (10 columns) |
| SQLite `integrity_check` | `ok` |
| Foreign key check | no problems |
| Service | `active`, still PID 729, 0 restarts |

# Closing Notes

In Part 78 we added integration tests for the approval API and built the execution gateway.

| Item | Result |
|---|---|
| Approval API routes | registered correctly (`_IncludedRouter`) |
| Integration tests | 5 passed (real tokens, temporary DB) |
| Approval and execution | separate (approval only records) |
| Execution gateway | `claimed → executing → succeeded / failed`; 15 passed |
| Tests | all 131 passed |
| Production DB | added `execution_records` |

In the next part, Part 79, we build the part that connects the execution gateway to the production DB.
