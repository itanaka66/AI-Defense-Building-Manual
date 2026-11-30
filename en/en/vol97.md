---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 97: Checking the Report over HTTP in the Shadow Environment"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 97 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 96 we built a shadow environment separated from production (`127.0.0.1:8001`). Here we issue a verification API token only in the shadow DB, and confirm that the fifth agent's report goes into the HTTP response and that token scopes are separated.

| Item | Details |
|---|---|
| Verification token | `analyze` scope only, valid for 1 day, issued only in the shadow DB |
| Plain-text token | not shown on screen or in logs; saved in a file only the `ai-defense` user can read |
| Saving analysis history | replaced with a stand-in in the tests, so nothing is saved to the DB |

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)
- Token IDs are not printed in this book.

# Chapter 1: Checking How Tokens Work

> **Run on: VM 230**

```bash
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== API TOKEN IMPLEMENTATION ====="
sed -n '1,280p' "$SHADOW/app/services/api_tokens.py"

echo
echo "===== AUTHENTICATION IMPLEMENTATION ====="
sed -n '1,260p' "$SHADOW/app/core/api_auth.py"

echo
echo "===== TOKEN MANAGEMENT ROUTES ====="
grep -R -n -E \
  'create_api_token|issue_api_token|revoke_api_token|api.tokens|token' \
  "$SHADOW/app/api" "$SHADOW/app/cli" | head -100

echo
echo "===== TOKEN TEST HELPERS ====="
grep -R -n -E \
  'create_api_token|token_hash|Authorization.*Bearer|Bearer ' \
  /opt/ai-defense-manager/tests | head -100
```

Verification tokens can be issued with `issue_token()`; the plain text is not stored in the DB, only the hash. A token has the form `token_id.secret`, and authentication matches only the secret part after the `.` with SHA-256.

# Chapter 2: Revoking a Token Registered in the Production DB by Mistake

> **Caution:** In the original build, the first verification token was **registered not in the shadow DB but in the production DB**. This was because the Python used for issuing loaded the modules from the production source, not the shadow copy, and used the production DB's `DB_PATH`. The shadow API did not accept that token (the shadow DB had no row for that token ID), and investigating revealed this. When issuing a token, always confirm before issuing that the loaded modules and the DB path belong to the shadow environment (the steps in the next chapter do so).

Although its plain text was not disclosed, the token registered in the production DB by mistake could be used to authenticate to the production API. In the original build, after obtaining approval, only that one token ID was revoked in the production DB (22:31:20 UTC on 2026-11-27; `REVOCATION_UPDATED: True`, and authentication after revocation was `False`). No other tokens, DB rows or the production service were touched. The revocation steps contain the token ID, so they are not printed in this book.

# Chapter 3: Reissuing the Token in the Shadow DB

Before issuing, we confirm that the location of the modules Python loads and the DB path are those of the shadow environment, and stop on the spot if not.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  TOKEN_FILE="$TOKEN_FILE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
from pathlib import Path

shadow = Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

from app.services import analysis_history
from app.services import api_tokens

expected_db = shadow / "data" / "ai-defense-shadow.db"
actual_db = Path(analysis_history.DB_PATH).resolve()
module_path = Path(api_tokens.__file__).resolve()

print("TOKEN_MODULE:", module_path)
print("TOKEN_DATABASE:", actual_db)

if not module_path.is_relative_to(shadow):
    raise SystemExit("ABORT: token module is not from shadow directory")

if actual_db != expected_db:
    raise SystemExit("ABORT: token database is not the shadow database")

token_id, plaintext = api_tokens.issue_token(
    name="isolated-http-report-test",
    scopes={"analyze"},
    expires_in_days=1,
    actor="isolated-test",
)

token_path = Path(os.environ["TOKEN_FILE"])
token_path.write_text(plaintext, encoding="ascii")
token_path.chmod(0o600)

if token_path.stat().st_uid != os.getuid():
    raise SystemExit("ABORT: token file owner mismatch")

if not api_tokens.verify_token(plaintext, "analyze"):
    raise SystemExit("ABORT: newly issued token verification failed")

print("ISSUED_TOKEN_ID:", token_id)
print("TOKEN_SCOPE: analyze")
print("TOKEN_FILE_OWNER_UID:", token_path.stat().st_uid)
print("TOKEN_FILE_MODE:", oct(token_path.stat().st_mode & 0o777))
print("SHADOW_TOKEN_ISSUANCE: PASS")
PY
```

| Item | Result |
|---|---|
| Loaded modules | from the shadow side |
| DB | `/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db` |
| Scope | `analyze` only |
| Token file | UID 999 (`ai-defense`), `0600` |
| Authentication right after issuance | succeeded |

# Chapter 4: Checking the Report over HTTP

## 4.1 The Report HTTP Test

With the new token, we check the shadow API's analysis endpoint. The orchestrator is replaced with a stand-in and history saving is stopped.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"
FIXTURE="$SHADOW/data/security_analysis_test_fixtures.py"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" TOKEN_FILE="$TOKEN_FILE" FIXTURE="$FIXTURE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib.util
import os
from pathlib import Path
from unittest.mock import AsyncMock, patch
from uuid import uuid4

os.chdir("/var/tmp/ai-defense-manager-shadow")

spec = importlib.util.spec_from_file_location(
    "security_analysis_test_fixtures", os.environ["FIXTURE"]
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

import app.main
from fastapi.testclient import TestClient

token = Path(os.environ["TOKEN_FILE"]).read_text(encoding="ascii").strip()
event = module.make_event()
request_id = uuid4()
result = module.make_result(event.event_id, request_id)

orchestrator = type(
    "MockOrchestrator", (),
    {"analyze": AsyncMock(return_value=result)},
)()

payload = {
    "request_id": str(request_id),
    "events": [event.model_dump(mode="json")],
    "analysis_context": "Isolated HTTP integration test",
    "requested_language": "ja",
}

with (
    TestClient(app.main.app) as client,
    patch("app.api.analysis.SecurityAnalysisOrchestrator",
          return_value=orchestrator),
    patch("app.api.analysis.save_analysis") as save,
):
    response = client.post(
        "/api/v1/analysis",
        headers={"Authorization": f"Bearer {token}"},
        json=payload,
    )

assert response.status_code == 200, response.text[:1000]
report = response.json().get("report")
assert isinstance(report, dict)
assert report["event_count"] == 1
assert report["severity"] == "high"
assert report["policy_allowed"] is True
assert report["summary"] == "HTTP integration security report"
assert orchestrator.analyze.await_count == 1
assert save.call_count == 1

print("HTTP_STATUS:", response.status_code)
print("REPORT_PRESENT: True")
print("REPORT_SERIALIZATION: PASS")
print("ORCHESTRATOR_CALL_COUNT:", orchestrator.analyze.await_count)
print("SAVE_INTERCEPTED_CALL_COUNT:", save.call_count)
print("DATABASE_PERSISTENCE_SUPPRESSED: True")
print("ISOLATED_HTTP_REPORT_TEST: PASS")
PY
```

| Item checked | Result |
|---|---|
| HTTP status | 200 |
| Report | present (Japanese, severity high, 1 event, policy allowed, `notify`) |
| JSON conversion | passed |
| Orchestrator calls | 1 |
| Calls to the history-saving function | 1 (a stand-in, so nothing is saved to the real DB) |

## 4.2 Token Scope Separation

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  TOKEN_FILE="$TOKEN_FILE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
from pathlib import Path

os.chdir(os.environ["SHADOW"])

from app.services import analysis_history
from app.services import api_tokens

shadow = Path(os.environ["SHADOW"]).resolve()
expected_db = shadow / "data" / "ai-defense-shadow.db"

assert Path(api_tokens.__file__).resolve().is_relative_to(shadow)
assert Path(analysis_history.DB_PATH).resolve() == expected_db

token = Path(os.environ["TOKEN_FILE"]).read_text(
    encoding="ascii"
).strip()

print("DATABASE_IS_SHADOW:", True)

assert api_tokens.verify_token(token, "analyze") is True
print("ANALYZE_SCOPE: PASS")

for scope in ("read", "approve", "recovery"):
    try:
        result = api_tokens.verify_token(token, scope)
    except PermissionError:
        print(f"{scope.upper()}_SCOPE: DENIED_AS_EXPECTED")
    else:
        raise AssertionError(
            f"Unexpected permission result for {scope}: {result}"
        )

assert api_tokens.verify_token("invalid-token", "analyze") is False
print("INVALID_TOKEN_REJECTION: PASS")

assert api_tokens.verify_token(token, "unknown") is False
print("UNKNOWN_SCOPE_REJECTION: PASS")

print("TOKEN_SCOPE_ISOLATION: PASS")
PY
```

| Item checked | Result |
|---|---|
| analyze | allowed |
| read, approve, recovery | rejected |
| Invalid token | rejected |
| Undefined scope | rejected |
| DB referred to | the shadow DB |

No privilege escalation occurred.

## 4.3 Audit Records and Consistency in the Shadow DB

In the original build, we also confirmed in the shadow DB that `integrity_check` was `ok`, the verification token was unrevoked and `analyze` only, there was 1 audit log entry for issuing the token (`isolated-test`), and the analysis history remained at 4 (because saving was stopped in the HTTP test).

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
DB="$SHADOW/data/ai-defense-shadow.db"

runuser -u ai-defense -- env DB="$DB" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3

con = sqlite3.connect(f"file:{os.environ['DB']}?mode=ro", uri=True)
con.row_factory = sqlite3.Row

print("===== FOREIGN KEY CHECK =====")
violations = con.execute("PRAGMA foreign_key_check").fetchall()
print("FOREIGN_KEY_VIOLATIONS:", len(violations))
for row in violations[:20]:
    print(tuple(row))

print()
print("===== TABLE COUNTS =====")
tables = [
    "action_approvals",
    "action_proposals",
    "analysis_evidence",
    "analysis_runs",
    "api_tokens",
    "audit_logs",
    "dependency_monitor_history",
    "dependency_monitor_state",
    "execution_records",
    "notification_outbox",
]

for table in tables:
    count = con.execute(
        f'SELECT COUNT(*) FROM "{table}"'
    ).fetchone()[0]
    print(f"{table}: {count}")

print()
print("===== FOREIGN KEY DEFINITIONS =====")
for table in tables:
    refs = con.execute(
        f'PRAGMA foreign_key_list("{table}")'
    ).fetchall()
    for ref in refs:
        print(
            f"{table}.{ref['from']} -> "
            f"{ref['table']}.{ref['to']}"
        )

con.close()

if violations:
    raise SystemExit("FOREIGN_KEY_CHECK_FAILED")

print("SHADOW_DATABASE_REFERENTIAL_INTEGRITY: PASS")
PY
```

| Item checked | Result |
|---|---:|
| Foreign key violations | 0 |
| analysis_runs | 4 |
| analysis_evidence | 28 |
| action_proposals | 4 |
| action_approvals | 4 |
| execution_records | 0 |

# Chapter 5: Confirming There Is No Effect on Production

In the original build, we also examined the production DB read-only and confirmed the following.

| Item | Production | Shadow |
|---|---:|---:|
| `integrity_check` | ok | ok |
| Number of tables | 10 | 10 |
| Foreign key violations | 0 | 0 |
| analysis_runs | 4 | 4 |
| analysis_evidence | 28 | 28 |

There are 3 API token rows in production. Revocation is not deletion, so the row of the revoked token remains too. Production has one more audit log entry than the shadow, which is the audit record of the revocation in Chapter 2.

The inventory of production tokens is as follows.

| Token | Scopes | State |
|---|---|---|
| ai-defense-client | analyze / read | valid |
| ai-defense-approval-operator | approve | valid |
| isolated-shadow-analysis-test (the one registered by mistake) | analyze | revoked |

The two existing tokens remain valid, and the production service has not been restarted.

# Closing Notes

In Part 97 we checked the fifth agent's report over HTTP in the shadow environment.

| Item | Result |
|---|---|
| Token registered in production by mistake | revoked (the other tokens remain valid) |
| Verification token | reissued only in the shadow DB (`analyze`, 1 day) |
| HTTP report | 200, with the report JSON |
| Scope separation | only analyze allowed; everything else rejected |
| DB | shadow and production both consistent, no foreign key violations |

In the next part, Part 98, we run HTTP tests through the real orchestrator and audit the differences between the production and shadow sources.
