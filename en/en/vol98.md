---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 98: HTTP Tests Through the Real Orchestrator and a Diff Audit"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 98 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 97 we replaced the orchestrator with a stand-in and confirmed that the report goes into the HTTP response. Here we do the following.

1. Send an analysis request over HTTP to the shadow API through the real `SecurityAnalysisOrchestrator` and `SecurityReportAgent`
2. Audit the differences between the production and shadow sources, and confirm there are no unintended changes other than the fifth agent
3. Investigate the case where Japanese characters in a test report appeared to be missing

Only the LLM analysis is replaced with a fixed test response, saving to the DB is stopped, and there is no connection to Ollama or Wazuh. The production process (PID 724) is not touched.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: The Production and Shadow Processes

> **Run on: VM 230**

```bash
set -e

PID=724

echo "===== PROCESS ====="
ps -p "$PID" -o pid,user,lstart,etime,args

echo
echo "===== PROCESS STATUS ====="
grep -E '^(Name|State|Threads|VmRSS):' "/proc/$PID/status"

echo
echo "===== LOADED PYTHON MODULES ====="
grep -E '/opt/ai-defense-manager/app/(agents|schemas)/' \
  "/proc/$PID/maps" |
  awk '{print $NF}' |
  sort -u |
  head -80

echo
echo "===== NEW AGENT SOURCE FILES ====="
stat -c '%n | modified=%y | size=%s' \
  /opt/ai-defense-manager/app/agents/security_report.py \
  /opt/ai-defense-manager/app/schemas/security_report.py

echo
echo "===== PRODUCTION HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8000/health
echo
```

> **Run on: VM 230**

```bash
set -e

PID=724

echo "===== COMMAND LINE ====="
tr '\0' ' ' < "/proc/$PID/cmdline"
echo

echo
echo "===== WORKING DIRECTORY ====="
readlink -f "/proc/$PID/cwd"

echo
echo "===== EXECUTABLE ====="
readlink -f "/proc/$PID/exe"

echo
echo "===== PYTHON ENVIRONMENT (SAFE FIELDS ONLY) ====="
tr '\0' '\n' < "/proc/$PID/environ" |
  grep -E '^(VIRTUAL_ENV|PYTHONPATH|PYTHONHOME|PWD)=' || true

echo
echo "===== SHADOW PROCESS ====="
if test -f /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid; then
  SPID=$(cat /var/tmp/ai-defense-manager-shadow/data/uvicorn.pid)
  ps -p "$SPID" -o pid,user,lstart,etime,args
else
  echo "SHADOW_PID_FILE_MISSING"
fi
```

| Item | Production | Shadow |
|---|---|---|
| PID | 724 | 21984 |
| Port | 8000 | 8001 |
| Working directory | `/opt/ai-defense-manager` | an independent directory |
| User | ai-defense | ai-defense |

Production starts `app.main:app` from `/opt/ai-defense-manager`, and `PYTHONPATH` is not set. Python sources do not appear in `/proc/724/maps` because Python does not memory-map its sources.

# Chapter 2: Going Through the Real Orchestrator

## 2.1 Processing Order and External Connections

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== ORCHESTRATOR ====="
sed -n '1,300p' "$SHADOW/app/agents/security_analysis_orchestrator.py"

echo
echo "===== REPORT AGENT ====="
sed -n '1,260p' "$SHADOW/app/agents/security_report.py"

echo
echo "===== ANALYSIS API ROUTE REFERENCES ====="
grep -R -n -E 'SecurityAnalysisOrchestrator|analyze\(|save_analysis|fetch.*wazuh' \
  "$SHADOW/app/api" "$SHADOW/app/routers" 2>/dev/null |
  head -100 || true
```

> **Run on: VM 230**

```bash
set -e

FILE=/var/tmp/ai-defense-manager-shadow/app/agents/security_analysis_orchestrator.py

echo "===== ORCHESTRATOR SOURCE ====="
sed -n '1,280p' "$FILE"

echo
echo "===== EXTERNAL CALLS IN AGENT PIPELINE ====="
grep -n -E 'await |httpx|requests|ollama|Wazuh|fetch_|save_|SecurityReportAgent|\.generate\(' \
  "$FILE" \
  /var/tmp/ai-defense-manager-shadow/app/agents/log_analysis.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/threat_analysis.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/incident_correlation.py \
  /var/tmp/ai-defense-manager-shadow/app/agents/defense_policy.py \
  2>/dev/null || true
```

The orchestrator processes in the following order.

1. `IncidentCorrelationAgent.analyze()`: event correlation
2. `ThreatAnalysisAgent.analyze()`: threat analysis
3. `DefensePolicyAgent.evaluate()`: the server-side policy decision
4. `SecurityReportAgent.generate()`: the fifth agent's report
5. The four results are put into `SecurityAnalysisResult`

The fifth agent runs after the policy decision, and there is no processing that executes actions. Threat analysis calls log analysis with `await`, which connects to the LLM further down, so only that is replaced.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== ANALYSIS ROUTE ====="
sed -n '1,180p' "$SHADOW/app/api/analysis.py"

echo
echo "===== THREAT ANALYSIS ====="
sed -n '1,180p' "$SHADOW/app/agents/threat_analysis.py"

echo
echo "===== LOG ANALYSIS SERVICE ====="
sed -n '1,240p' "$SHADOW/app/agents/log_analysis.py"

echo
echo "===== ANALYSIS REQUEST SCHEMA ====="
sed -n '1,260p' "$SHADOW/app/schemas/analysis.py"

echo
echo "===== PROPOSAL SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/analysis_proposal.py"
```

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== SECURITY EVENT SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/security_event.py"

echo
echo "===== EXISTING HTTP TEST FIXTURE ====="
grep -n -A100 -B15 -E 'SecurityEvent|AIAnalysisRequest|events|HTTP integration|test_' \
  "$SHADOW/data/security_analysis_test_fixtures.py" |
  head -220
```

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DEFENSE POLICY ====="
sed -n '1,300p' "$SHADOW/app/agents/defense_policy.py"

echo
echo "===== INCIDENT CORRELATION ====="
sed -n '1,300p' "$SHADOW/app/agents/incident_correlation.py"

echo
echo "===== RESPONSE SCHEMA ====="
sed -n '1,280p' "$SHADOW/app/schemas/security_analysis_response.py"
```

## 2.2 The HTTP Test

We prepare two events from the same agent, in the same category, within 10 minutes, to form a correlation cluster. The fixed LLM response is `NOTIFY`, and no executing actions such as blocking are used. The notification proposal is allowed by the policy but ends up requiring human approval.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
from datetime import datetime, timedelta, timezone
from uuid import uuid4
from unittest.mock import AsyncMock, patch

os.chdir(os.environ["SHADOW"])

from fastapi.testclient import TestClient
from app.main import app
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction

token_path = pathlib.Path(
    "/var/tmp/ai-defense-manager-shadow/data/test-analyze-token.txt"
)
token = token_path.read_text().strip()
assert token, "isolated test token is empty"

event_id_1 = uuid4()
event_id_2 = uuid4()
request_id = uuid4()
now = datetime.now(timezone.utc)

proposal = AIAnalysisProposal(
    summary="シャドウ環境の統合テスト用通知提案",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id_1, event_id_2],
    recommended_action=RecommendedAction.NOTIFY,
    reasoning="同一エージェントから短時間に発生した認証イベントを確認",
)

async_analyze = AsyncMock(return_value=proposal)

payload = {
    "request_id": str(request_id),
    "requested_language": "ja",
    "events": [
        {
            "event_id": str(event_id_1),
            "source": "internal",
            "observed_at": now.isoformat(),
            "severity": "high",
            "agent_id": "shadow-test-agent",
            "agent_name": "Shadow Test Agent",
            "event_category": "authentication",
            "event_summary": "Shadow integration test event 1",
        },
        {
            "event_id": str(event_id_2),
            "source": "internal",
            "observed_at": (now + timedelta(seconds=30)).isoformat(),
            "severity": "high",
            "agent_id": "shadow-test-agent",
            "agent_name": "Shadow Test Agent",
            "event_category": "authentication",
            "event_summary": "Shadow integration test event 2",
        },
    ],
}

with (
    patch("app.agents.log_analysis.analyze_events", new=async_analyze),
    patch("app.api.analysis.save_analysis") as save_mock,
):
    client = TestClient(app)
    try:
        response = client.post(
            "/api/v1/analysis",
            json=payload,
            headers={"Authorization": f"Bearer {token}"},
        )
    finally:
        client.close()

print("HTTP_STATUS:", response.status_code)
assert response.status_code == 200, response.text

body = response.json()
report = body.get("report")
assert report is not None, "report missing from HTTP response"

print("REPORT_PRESENT: True")
print("REPORT_LANGUAGE:", report["requested_language"])
print("REPORT_SEVERITY:", report["severity"])
print("REPORT_EVENT_COUNT:", report["event_count"])
print("REPORT_EVIDENCE_COUNT:", len(report["evidence_event_ids"]))
print("REPORT_CORRELATED_COUNT:", len(report["correlated_event_ids"]))
print("REPORT_POLICY_ALLOWED:", report["policy_allowed"])
print("REPORT_ACTION_TYPE:", report["policy_action_type"])
print("REPORT_HUMAN_APPROVAL_REQUIRED:", report["requires_human_approval"])
print("REPORT_SUMMARY:", report["summary"])
print("THREAT_ANALYSIS_STUB_CALL_COUNT:", async_analyze.call_count)
print("SAVE_ANALYSIS_CALL_COUNT:", save_mock.call_count)

assert report["requested_language"] == "ja"
assert report["event_count"] == 2
assert len(report["evidence_event_ids"]) == 2
assert len(report["correlated_event_ids"]) == 2
assert report["policy_allowed"] is True
assert report["policy_action_type"] == "notify"
assert report["requires_human_approval"] is True
assert async_analyze.call_count == 1
assert save_mock.call_count == 1

print("REAL_ORCHESTRATOR_HTTP_REPORT_TEST: PASS")
print("DATABASE_PERSISTENCE_SUPPRESSED: PASS")
print("EXTERNAL_AI_AND_WAZUH_CALLS: SUPPRESSED")
PY
```

| Item checked | Result |
|---|---|
| HTTP response | 200 |
| Japanese report | OK |
| 2 events, evidence event IDs | match |
| Incident correlation | both succeeded |
| Defense policy | allowed (`notify`) |
| Request for human approval | True |
| Calls to the replacement LLM analysis | 1 |
| Saving to the DB, communication with Ollama and Wazuh | stopped |

The notification action was only proposed, not executed.

> **Caution:** In this test's output, `REPORT_SUMMARY` appeared to show the end of the Japanese test input `シャドウ環境の統合テスト用通知提案` ("notification proposal for the shadow environment integration test") as `知提案`, with characters missing. We investigate this in Chapter 4.

## 2.3 The DB After the Test

> **Run on: VM 230**

```bash
set -e

SHADOW_DB=/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db
PROD_DB=/opt/ai-defense-manager/data/ai-defense.db

echo "===== SHADOW DATABASE ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$SHADOW_DB" <<'PY'
import sqlite3
import sys

db = sys.argv[1]
con = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_VIOLATIONS:",
      len(con.execute("PRAGMA foreign_key_check").fetchall()))

for table in (
    "analysis_runs",
    "analysis_evidence",
    "api_tokens",
    "audit_logs",
):
    count = con.execute(f'SELECT COUNT(*) FROM "{table}"').fetchone()[0]
    print(f"ROWS_{table}:", count)

con.close()
PY

echo
echo "===== PRODUCTION DATABASE (READ ONLY) ====="
runuser -u ai-defense -- \
  /opt/ai-defense-manager/venv/bin/python - "$PROD_DB" <<'PY'
import sqlite3
import sys

con = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
print("INTEGRITY:", con.execute("PRAGMA integrity_check").fetchone()[0])
print("FOREIGN_KEY_VIOLATIONS:",
      len(con.execute("PRAGMA foreign_key_check").fetchall()))
print("ANALYSIS_RUNS:",
      con.execute("SELECT COUNT(*) FROM analysis_runs").fetchone()[0])
con.close()
PY

echo
echo "===== PRODUCTION HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8000/health
echo

echo
echo "===== SHADOW HEALTH ====="
curl -sS --max-time 3 http://127.0.0.1:8001/health
echo
```

The shadow DB had `integrity_check` `ok`, 0 foreign key violations, and analysis history still at 4, so the HTTP test did not add history. The production DB was also `ok`, and both the production and shadow APIs were running normally.

# Chapter 3: Auditing the Differences Between Production and Shadow

> **Run on: VM 230**

```bash
set -e

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== PYTHON FILE LIST DIFFERENCE ====="
diff -u \
  <(cd "$PROD" && find app -type f -name '*.py' | sort) \
  <(cd "$SHADOW" && find app -type f -name '*.py' | sort) || true

echo
echo "===== CONTENT DIFFERENCE SUMMARY ====="
python3 - "$PROD" "$SHADOW" <<'PY'
import hashlib
import pathlib
import sys

prod = pathlib.Path(sys.argv[1]) / "app"
shadow = pathlib.Path(sys.argv[2]) / "app"

pfiles = {p.relative_to(prod) for p in prod.rglob("*.py") if p.is_file()}
sfiles = {p.relative_to(shadow) for p in shadow.rglob("*.py") if p.is_file()}

print("PRODUCTION_PYTHON_FILES:", len(pfiles))
print("SHADOW_PYTHON_FILES:", len(sfiles))
print("PRODUCTION_ONLY:", len(pfiles - sfiles))
print("SHADOW_ONLY:", len(sfiles - pfiles))

changed = []
for rel in sorted(pfiles & sfiles):
    a = hashlib.sha256((prod / rel).read_bytes()).hexdigest()
    b = hashlib.sha256((shadow / rel).read_bytes()).hexdigest()
    if a != b:
        changed.append(str(rel))

print("CONTENT_DIFFERENCES:", len(changed))
for name in changed:
    print("DIFFERENT:", name)
PY

echo
echo "===== FIFTH AGENT FILES ====="
stat -c '%n | %s bytes | %y' \
  "$PROD/app/agents/security_report.py" \
  "$PROD/app/schemas/security_report.py" \
  "$SHADOW/app/agents/security_report.py" \
  "$SHADOW/app/schemas/security_report.py"

echo
echo "===== KEY INTEGRATION FILES ====="
for f in \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py \
  app/api/analysis.py \
  app/api/wazuh.py
do
  echo "--- $f"
  sha256sum "$PROD/$f" "$SHADOW/$f"
done
```

| Item | Result |
|---|---|
| Number of Python files | 39 in production, 39 in shadow |
| Files present on only one side | 0 |
| Files with different contents | 1 (`app/services/analysis_history.py`) |
| The fifth agent's two files | identical |
| Orchestrator, API, response schema | SHA-256 matches |

> **Run on: VM 230**

```bash
set -e

echo "===== ANALYSIS HISTORY SOURCE DIFF ====="
diff -u \
  /opt/ai-defense-manager/app/services/analysis_history.py \
  /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py || true

echo
echo "===== DATABASE PATH REFERENCES ====="
grep -n -E 'DB_PATH|ai-defense\.db|shadow' \
  /opt/ai-defense-manager/app/services/analysis_history.py \
  /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py

echo
echo "===== PRODUCTION SOURCE HASH ====="
sha256sum /opt/ai-defense-manager/app/services/analysis_history.py

echo
echo "===== SHADOW SOURCE HASH ====="
sha256sum /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
```

The only difference was the one `DB_PATH` line in `analysis_history.py`, the change made to separate the shadow DB (Part 96). It is not a change to the application's processing.

> **Run on: VM 230**

```bash
set -e

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== DEPENDENCY LOCK ====="
if cmp -s "$PROD/requirements.lock" "$SHADOW/requirements.lock"; then
  echo "REQUIREMENTS_LOCK: IDENTICAL"
else
  echo "REQUIREMENTS_LOCK: DIFFERENT"
  diff -u "$PROD/requirements.lock" "$SHADOW/requirements.lock" || true
fi

echo
echo "===== ROOT DEPENDENCY / CONFIG FILES ====="
for f in requirements.txt requirements.lock pyproject.toml setup.cfg pytest.ini alembic.ini; do
  if [ -f "$PROD/$f" ]; then
    printf '%s: ' "$f"
    sha256sum "$PROD/$f" | awk '{print $1}'
  fi
done

echo
echo "===== NON-PYTHON APP FILE DIFFERENCES ====="
diff -u \
  <(cd "$PROD" && find app -type f ! -name '*.py' ! -path '*/__pycache__/*' | sort) \
  <(cd "$SHADOW" && find app -type f ! -name '*.py' ! -path '*/__pycache__/*' | sort) || true

echo
echo "===== NON-PYTHON APP CONTENT CHECK ====="
python3 - "$PROD/app" "$SHADOW/app" <<'PY'
import hashlib
import pathlib
import sys

prod = pathlib.Path(sys.argv[1])
shadow = pathlib.Path(sys.argv[2])

def files(root):
    return {
        p.relative_to(root)
        for p in root.rglob("*")
        if p.is_file()
        and p.suffix != ".py"
        and "__pycache__" not in p.parts
    }

a, b = files(prod), files(shadow)
print("PRODUCTION_FILES:", len(a))
print("SHADOW_FILES:", len(b))
print("PRODUCTION_ONLY:", len(a - b))
print("SHADOW_ONLY:", len(b - a))

changed = []
for rel in sorted(a & b):
    h1 = hashlib.sha256((prod / rel).read_bytes()).hexdigest()
    h2 = hashlib.sha256((shadow / rel).read_bytes()).hexdigest()
    if h1 != h2:
        changed.append(str(rel))

print("CONTENT_DIFFERENCES:", len(changed))
for name in changed:
    print("DIFFERENT:", name)
PY
```

The SHA-256 of `requirements.lock` matched, and the non-Python files inside `app/` matched in both number and content. For the fifth agent's source and the dependency packages, there are no unintended changes present only in the shadow environment.

# Chapter 4: Investigating the Missing Japanese Characters

## 4.1 The Sanitizer

> **Run on: VM 230**

```bash
set -e

cd /opt/ai-defense-manager

echo "===== SANITIZER DEFINITION ====="
grep -R -n -B 5 -A 45 \
  --include='*.py' \
  'def sanitize_analysis_text' \
  app

echo
echo "===== SANITIZER REFERENCES ====="
grep -R -n \
  --include='*.py' \
  'sanitize_analysis_text' \
  app tests || true

echo
echo "===== REPORT AGENT CLEANING LOGIC ====="
grep -n -B 8 -A 35 \
  -E 'def _clean|sanitize_analysis_text|summary|reasoning' \
  app/agents/security_report.py
```

SecurityReportAgent does not process strings itself; it passes them to `sanitize_analysis_text()`. The actual removal processing is `_sanitize_text()` inside it.

> **Run on: VM 230**

```bash
set -e

cd /opt/ai-defense-manager

echo "===== EVENT SANITIZER IMPLEMENTATION ====="
sed -n '1,95p' app/services/event_sanitizer.py

echo
echo "===== SANITIZER TESTS ====="
grep -R -n -B 3 -A 8 \
  --include='test_*.py' \
  -E 'sanitize_analysis_text|sanitize_event_summary|event_sanitizer' \
  tests || true

echo
echo "===== JAPANESE TEXT SANITIZATION ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_analysis_text

samples = [
    "シャドウ環境の統合テスト用通知提案",
    "通知",
    "通",
    "知",
    "シャドウ環境の統合テスト用知提案",
]

for value in samples:
    result = sanitize_analysis_text(value, 2000)
    print("INPUT :", repr(value))
    print("OUTPUT:", repr(result))
    print("UNCHANGED:", value == result)
    print()
PY
```

On screen, both input and output showed `知提案`, and the result was `UNCHANGED: True`. Python strings cannot be changed, so the sanitizer did not rewrite the original string. We check with Unicode code points whether characters were lost during terminal input or display.

> **Run on: VM 230**

```bash
set -e

cd /opt/ai-defense-manager

echo "===== SANITIZER SOURCE ====="
sed -n '1,90p' app/services/event_sanitizer.py

echo
echo "===== UNICODE FIDELITY TEST ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_analysis_text

samples = [
    "\u901a\u77e5",
    "\u30b7\u30e3\u30c9\u30a6\u74b0\u5883\u306e\u7d71\u5408\u30c6\u30b9\u30c8\u7528\u901a\u77e5\u63d0\u6848",
]

for original in samples:
    result = sanitize_analysis_text(original, 2000)

    print("INPUT_REPR:", ascii(original))
    print("OUTPUT_REPR:", ascii(result))
    print("INPUT_CODEPOINTS:", [f"U+{ord(c):04X}" for c in original])
    print("OUTPUT_CODEPOINTS:", [f"U+{ord(c):04X}" for c in result])
    print("UNCHANGED:", original == result)
    print()
PY
```

| Item checked | Result |
|---|---|
| Input `通知` | U+901A U+77E5 |
| Output `通知` | U+901A U+77E5 |
| Input and output of a long Japanese sentence | exactly match |

The sanitizer processes control characters, credentials, API keys, email addresses, IP addresses and so on, but has no rule that selectively deletes Japanese characters.

## 4.2 Before and After Creating the Report

> **Run on: VM 230**

```bash
set -e

cd /opt/ai-defense-manager

PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.agents.security_report import SecurityReportAgent
from app.services.event_sanitizer import sanitize_analysis_text

expected = "\u30b7\u30e3\u30c9\u30a6\u74b0\u5883\u306e\u7d71\u5408\u30c6\u30b9\u30c8\u7528\u901a\u77e5\u63d0\u6848"

print("EXPECTED:", ascii(expected))
print("SANITIZER:", ascii(sanitize_analysis_text(expected, 2000)))
print("AGENT_CLEAN:", ascii(SecurityReportAgent._clean(expected, 2000)))
print("SANITIZER_MATCH:", expected == sanitize_analysis_text(expected, 2000))
print("AGENT_CLEAN_MATCH:", expected == SecurityReportAgent._clean(expected, 2000))
PY
```

At all three stages, Unicode input, `sanitize_analysis_text()` and `SecurityReportAgent._clean()`, the code points of `通知提案` matched exactly. No cause of missing characters was found in the report-creating processing.

## 4.3 The Input of the Earlier HTTP Tests

> **Run on: VM 230**

```bash
set -e

FIXTURE=/var/tmp/ai-defense-manager-shadow/data/security_analysis_test_fixtures.py

echo "===== HTTP TEST FIXTURE STRING REFERENCES ====="
grep -n -B 5 -A 8 -E \
  '統合テスト|通知提案|REPORT_SUMMARY|summary|SecurityAnalysisOrchestrator' \
  "$FIXTURE" || true

echo
echo "===== REPORT SUMMARY TEST REFERENCES ====="
grep -R -n -B 4 -A 6 \
  --include='test_*.py' \
  -E '統合テスト用通知提案|REPORT_SUMMARY|SecurityReportAgent' \
  /opt/ai-defense-manager/tests || true
```

In the earlier HTTP tests, the input was `proposal.summary` = `Test analysis` and `report.summary` = `HTTP integration security report`, so the Japanese `通知提案` had not actually been checked. `シャドウ環境の統合テスト用通知提案` in Chapter 2 is a string set in separate execution code. Within the build records, a check of the Japanese string that includes the HTTP response has not been completed.

# Closing Notes

In Part 98 we ran HTTP tests through the real orchestrator and audited the differences between production and shadow.

| Item | Result |
|---|---|
| HTTP test through the real orchestrator | 200; correlation, policy and report normal; human approval required |
| DB | shadow history not increased; production and shadow both `ok` |
| Differences | only the one `DB_PATH` line in `analysis_history.py` |
| Dependency packages | `requirements.lock` matches |
| Japanese characters | not lost by the sanitizer or report processing; a check including the HTTP boundary is not yet done |
| Deployment to production | not yet (PID 724 still runs the old code) |

In the next part, Part 99, we recheck everything including the report language, and run a real LLM through the shadow environment.
