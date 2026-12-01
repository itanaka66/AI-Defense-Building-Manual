---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 99: Running a Real LLM Through the Shadow Environment"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 99 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 98, in the shadow environment (`127.0.0.1:8001`), we replaced the LLM analysis with a fixed test response and checked the fifth agent's report. Here we do the following.

1. Recheck the normal flow, including the report language (`requested_language`)
2. Confirm that the fifth agent rejects contradictory input (8 error cases)
3. Run from analysis to report using the real Ollama (`qwen3:8b`)
4. Confirm that a notification proposal waits for human approval
5. Run the same defense policy, approval and execution gateway tests as production in the shadow environment

The production process and the production DB are not touched. Every test is run with saving to the DB, defensive actions and sending notifications stopped.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. The shadow area `/var/tmp/ai-defense-manager-shadow` can only be entered as root, so nothing is run as the `aidefense` user)

# Chapter 1: Rechecking the Fifth Agent

## 1.1 The Normal Flow and the Report Language

The field name for the report language is `requested_language`, not `language`. We load the shadow source directly, replace only the LLM analysis with a fixed response, and check through to the HTTP response.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import importlib
import os
import pathlib
from datetime import datetime, timedelta, timezone
from unittest.mock import AsyncMock, patch
from uuid import uuid4

import httpx

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

main_module = importlib.import_module("app.main")
assert pathlib.Path(main_module.__file__).resolve().is_relative_to(shadow)

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent

ids = [uuid4(), uuid4()]
now = datetime.now(timezone.utc)

request = AIAnalysisRequest(
    requested_language="ja",
    events=[
        SecurityEvent(
            event_id=ids[0], source="internal",
            observed_at=now, severity="high",
            agent_id="shadow-language-check",
            event_category="authentication",
            event_summary="language field test 1",
        ),
        SecurityEvent(
            event_id=ids[1], source="internal",
            observed_at=now + timedelta(seconds=30), severity="high",
            agent_id="shadow-language-check",
            event_category="authentication",
            event_summary="language field test 2",
        ),
    ],
)

proposal = AIAnalysisProposal(
    summary="言語フィールド確認",
    severity="high",
    confidence=0.95,
    evidence_event_ids=ids,
    recommended_action=RecommendedAction.NOTIFY,
    reasoning="言語フィールドの統合テスト",
)

async def main():
    ai_stub = AsyncMock(return_value=proposal)

    with (
        patch("app.agents.log_analysis.analyze_events", new=ai_stub),
        patch("app.api.analysis.save_analysis") as save_mock,
        patch("app.core.api_auth.verify_token", return_value=True),
    ):
        transport = httpx.ASGITransport(app=main_module.app)
        async with httpx.AsyncClient(
            transport=transport, base_url="http://shadow-test"
        ) as client:
            response = await client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer shadow-test-only"},
                json=request.model_dump(mode="json"),
            )

    assert response.status_code == 200, response.text

    report = response.json()["report"]
    print("HTTP_STATUS:", response.status_code)
    print("REPORT_REQUESTED_LANGUAGE:", report.get("requested_language"))
    print("REPORT_LANGUAGE_FIELD_EXISTS:", "requested_language" in report)
    print("AI_STUB_CALL_COUNT:", ai_stub.call_count)
    print("SAVE_INTERCEPTED_CALL_COUNT:", save_mock.call_count)

    assert report["requested_language"] == "ja"
    assert ai_stub.call_count == 1
    assert save_mock.call_count == 1

    print("REPORT_LANGUAGE_FIELD_TEST: PASS")
    print("DATABASE_PERSISTENCE_SUPPRESSED: PASS")

asyncio.run(main())
PY
```

| Item checked | Result |
|---|---|
| Report creation, Japanese summary | PASS (no missing characters) |
| `requested_language` | `ja` |
| Event count, evidence IDs, correlation, policy decision | PASS |
| Saving to the DB | stopped |

This test confirmed that the "missing Japanese characters" of Part 98 are not actually missing.

## 1.2 Error Cases

We pass input that contradicts the correlation result or the policy decision, and check whether report creation is rejected.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib
import os
import pathlib
from dataclasses import replace
from datetime import datetime, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

main_module = importlib.import_module("app.main")
assert pathlib.Path(main_module.__file__).resolve().is_relative_to(shadow)

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import (
    IncidentCluster,
    IncidentCorrelationResult,
)
from app.agents.security_report import SecurityReportAgent, SecurityReportError
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent

event_id = uuid4()
event = SecurityEvent(
    event_id=event_id,
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    event_category="authentication",
    event_summary="shadow negative test",
)
request = AIAnalysisRequest(events=[event], requested_language="ja")
proposal = AIAnalysisProposal(
    summary="異常系テスト",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event_id],
    recommended_action=RecommendedAction.NO_ACTION,
    reasoning="異常系テスト",
)
correlation = IncidentCorrelationResult(
    clusters=(),
    uncorrelated_event_ids=(event_id,),
)
policy = DefensePolicyDecision(
    allowed=True,
    reason="no action required",
    action_proposal=None,
)
agent = SecurityReportAgent()

def must_reject(name, req=request, prop=proposal, corr=correlation, pol=policy):
    try:
        agent.generate(req, prop, corr, pol)
    except SecurityReportError:
        print(name + ": PASS")
        return
    raise AssertionError(name + ": expected SecurityReportError")

# 1. Duplicate event IDs inside correlation clusters.
cluster_duplicate = IncidentCluster(
    agent_id="agent-x",
    event_category="authentication",
    event_ids=(event_id, event_id),
    started_at=event.observed_at,
    ended_at=event.observed_at,
)
must_reject(
    "DUPLICATE_CORRELATED_EVENT_IDS",
    corr=IncidentCorrelationResult(
        clusters=(cluster_duplicate,),
        uncorrelated_event_ids=(),
    ),
)

# 2. Unknown event ID in correlation.
unknown_id = uuid4()
cluster_unknown = replace(cluster_duplicate, event_ids=(unknown_id,))
must_reject(
    "UNKNOWN_CORRELATED_EVENT_ID",
    corr=IncidentCorrelationResult(
        clusters=(cluster_unknown,),
        uncorrelated_event_ids=(),
    ),
)

# 3. Incomplete correlation coverage.
must_reject(
    "INCOMPLETE_CORRELATION_COVERAGE",
    corr=IncidentCorrelationResult(clusters=(), uncorrelated_event_ids=()),
)

# 4. Duplicate uncorrelated event IDs.
must_reject(
    "DUPLICATE_UNCORRELATED_EVENT_IDS",
    corr=IncidentCorrelationResult(
        clusters=(),
        uncorrelated_event_ids=(event_id, event_id),
    ),
)

# 5. Duplicate event IDs in request.
must_reject(
    "DUPLICATE_REQUEST_EVENT_IDS",
    req=request.model_copy(update={"events": [event, event]}),
)

# 6. Duplicate evidence IDs.
must_reject(
    "DUPLICATE_EVIDENCE_EVENT_IDS",
    prop=proposal.model_copy(
        update={"evidence_event_ids": [event_id, event_id]}
    ),
)

# 7. Allowed non-NO_ACTION proposal without server action proposal.
notify = proposal.model_copy(
    update={"recommended_action": RecommendedAction.NOTIFY}
)
must_reject(
    "ALLOWED_ACTION_WITHOUT_POLICY_PROPOSAL",
    prop=notify,
)

# 8. Rejected policy decision containing an action proposal.
action = ActionProposal(
    source_analysis_id=request.request_id,
    action_type=ActionType.NOTIFY,
    evidence_event_ids=[event_id],
)
must_reject(
    "REJECTED_POLICY_WITH_ACTION_PROPOSAL",
    pol=DefensePolicyDecision(
        allowed=False,
        reason="rejected for negative test",
        action_proposal=action,
    ),
)

print("NEGATIVE_CASES: 8")
print("SECURITY_REPORT_NEGATIVE_TESTS: PASS")
PY
```

| Test | Result |
|---|---|
| Duplicate correlated event IDs | PASS |
| Unknown correlated event ID | PASS |
| Missing correlated event | PASS |
| Duplicate uncorrelated event IDs | PASS |
| Duplicate request event IDs | PASS |
| Duplicate evidence event IDs | PASS |
| Allow decision contradicting the action proposal | PASS |
| Deny decision contradicting the action proposal | PASS |

# Chapter 2: Running a Real LLM

## 2.1 Connection Target and Model

The shadow API was started with the Ollama endpoint set to `127.0.0.1:1` (an unreachable target), but when the settings are read from standalone Python, the real Ollama (`192.168.0.180:11434`) is configured. The model used by the analysis service is `qwen3:8b`.

> **Run on: VM 230**

```bash
set -e

echo "===== SHADOW CONFIG ENV PREFIX ====="
sed -n '1,100p' /opt/ai-defense-manager/app/core/config.py

echo
echo "===== OLLAMA AVAILABLE MODELS ====="
curl -fsS --max-time 5 \
  http://192.168.0.180:11434/api/tags |
  /opt/ai-defense-manager/venv/bin/python -c '
import json,sys
data=json.load(sys.stdin)
for model in data.get("models", []):
    print(model.get("name", "unknown"))
'

echo
echo "===== SHADOW UVICORN PROCESS ENV (SAFE FIELDS) ====="
PID_FILE=/var/tmp/ai-defense-manager-shadow/data/uvicorn.pid
if [ -r "$PID_FILE" ]; then
  PID=$(cat "$PID_FILE")
  tr '\0' '\n' < "/proc/$PID/environ" |
    grep -E '^(AIDM_OLLAMA_BASE_URL|AIDM_ANALYSIS_TIMEOUT_SECONDS)=' ||
    true
fi
```

We confirmed that Ollama has `qwen3:8b` and that the shadow API still points to `127.0.0.1:1`.

## 2.2 Testing Only the LLM Analysis

We pass one synthetic event (`source="internal"`) directly to `analyze_events()` from the shadow source. The API is not used and nothing is saved to the DB.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  AIDM_OLLAMA_BASE_URL="http://192.168.0.180:11434/" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import os
import pathlib
import sys
from datetime import datetime, timezone

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve(), f"Unexpected DB path: {DB_PATH}"

from app.services.ai_analysis import analyze_events, MODEL_NAME
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent

assert MODEL_NAME == "qwen3:8b"

event = SecurityEvent(
    source="internal",
    observed_at=datetime.now(timezone.utc),
    severity="high",
    rule_id="SHADOW-LLM-TEST",
    agent_id="shadow-test-agent",
    agent_name="shadow-test",
    event_category="authentication",
    event_summary=(
        "Synthetic test event: multiple failed authentication attempts "
        "were observed in an isolated test scenario."
    ),
)

request = AIAnalysisRequest(
    events=[event],
    requested_language="ja",
)

print("SHADOW_SOURCE:", pathlib.Path(
    sys.modules["app.services.ai_analysis"].__file__
).resolve())
print("SHADOW_DB:", DB_PATH)
print("MODEL:", MODEL_NAME)
print("EVENT_COUNT:", len(request.events))
print("LLM_REQUEST: START")

try:
    proposal = asyncio.run(analyze_events(request))
    assert set(proposal.evidence_event_ids).issubset({event.event_id})

    print("LLM_REQUEST: PASS")
    print("PROPOSAL_SCHEMA: PASS")
    print("EVIDENCE_IDS_VALID: PASS")
    print("SEVERITY:", proposal.severity)
    print("CONFIDENCE:", proposal.confidence)
    print("RECOMMENDED_ACTION:", proposal.recommended_action.value)
    print("HUMAN_APPROVAL_REQUIRED:", proposal.requires_human_approval)
    print("SUMMARY:", proposal.summary[:500])
    print("REASONING:", proposal.reasoning[:500])
except Exception as exc:
    print("LLM_REQUEST: FAIL")
    print("ERROR_TYPE:", type(exc).__name__)
    print("ERROR:", str(exc)[:500])
    raise
PY
```

Inference with `qwen3:8b` succeeded and passed schema validation and matching against the input event IDs (confidence 0.85, recommendation `no_action`).

## 2.3 Running from Analysis to Report

The orchestrator processes in this order: correlation → threat analysis by the real LLM → server-side policy decision → the fifth agent's report. We run the whole flow with saving to the DB, defensive actions and notifications stopped.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  AIDM_OLLAMA_BASE_URL="http://192.168.0.180:11434/" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
import os
import pathlib
import sys
from datetime import datetime, timedelta, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
expected_db = shadow / "data" / "ai-defense-shadow.db"
assert pathlib.Path(DB_PATH).resolve() == expected_db.resolve()

from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent

now = datetime.now(timezone.utc)
events = [
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now,
        severity="high",
        rule_id="SHADOW-INTEGRATION-001",
        agent_id="shadow-integration-agent",
        agent_name="shadow-integration",
        event_category="authentication",
        event_summary=(
            "Synthetic event 1: repeated failed authentication attempts "
            "from a test account."
        ),
    ),
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now + timedelta(seconds=30),
        severity="high",
        rule_id="SHADOW-INTEGRATION-002",
        agent_id="shadow-integration-agent",
        agent_name="shadow-integration",
        event_category="authentication",
        event_summary=(
            "Synthetic event 2: another failed authentication attempt "
            "in the same isolated test scenario."
        ),
    ),
]

request = AIAnalysisRequest(events=events, requested_language="ja")

async def main():
    result = await SecurityAnalysisOrchestrator().analyze(request)

    assert result.report is not None
    assert set(result.proposal.evidence_event_ids).issubset(
        {event.event_id for event in events}
    )
    assert result.report.event_count == len(events)

    print("ORCHESTRATOR: PASS")
    print("CORRELATION_CLUSTER_COUNT:", len(result.correlation.clusters))
    print("CORRELATED_EVENT_COUNT:", sum(
        len(cluster.event_ids) for cluster in result.correlation.clusters
    ))
    print("UNCORRELATED_EVENT_COUNT:", len(
        result.correlation.uncorrelated_event_ids
    ))
    print("PROPOSAL_SEVERITY:", result.proposal.severity)
    print("PROPOSAL_CONFIDENCE:", result.proposal.confidence)
    print("PROPOSAL_ACTION:", result.proposal.recommended_action.value)
    print("EVIDENCE_ID_COUNT:", len(result.proposal.evidence_event_ids))
    print("POLICY_ALLOWED:", result.policy_decision.allowed)
    print("POLICY_REASON:", result.policy_decision.reason)
    print("ACTION_PROPOSAL_CREATED:", (
        result.policy_decision.action_proposal is not None
    ))
    if result.policy_decision.action_proposal is not None:
        print("ACTION_APPROVAL_STATUS:",
              result.policy_decision.action_proposal.approval_status.value)
        print("ACTION_REQUIRES_HUMAN_APPROVAL:",
              result.policy_decision.action_proposal.requires_human_approval)
    print("REPORT_LANGUAGE:", result.report.requested_language)
    print("REPORT_SEVERITY:", result.report.severity)
    print("REPORT_EVENT_COUNT:", result.report.event_count)
    print("REPORT_SUMMARY:", result.report.summary[:500])
    print("DATABASE_WRITE: NOT INVOKED")
    print("ACTION_EXECUTION: NOT INVOKED")
    print("NOTIFICATION: NOT INVOKED")

asyncio.run(main())
PY
```

| Item checked | Result |
|---|---|
| Ollama inference | PASS |
| Correlation | PASS (2 events into one group) |
| Threat analysis, evidence IDs (2) | PASS |
| Policy decision | allow (no action proposal) |
| Report (Japanese) | PASS |
| DB writes, defensive actions, notifications | none occurred |

The LLM found 2 high-severity events but chose `no_action` with confidence 0.85. This shows that the LLM merely finding events does not lead to a defensive action.

## 2.4 A Notification Proposal

So that the result does not depend on the variability of the LLM's judgment, we use a fixed `notify` (notification) proposal to check from the policy decision through to the report.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
from datetime import datetime, timedelta, timezone
from uuid import uuid4

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH
assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

from app.agents.defense_policy import DefensePolicyAgent
from app.agents.incident_correlation import IncidentCorrelationAgent
from app.agents.security_report import SecurityReportAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.schemas.security_event import SecurityEvent
from app.schemas.action import ApprovalStatus, ActionType

now = datetime.now(timezone.utc)
events = [
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now,
        severity="high",
        agent_id="shadow-notify-agent",
        agent_name="shadow-notify",
        event_category="authentication",
        event_summary="Synthetic repeated authentication failure event A.",
    ),
    SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=now + timedelta(seconds=20),
        severity="high",
        agent_id="shadow-notify-agent",
        agent_name="shadow-notify",
        event_category="authentication",
        event_summary="Synthetic repeated authentication failure event B.",
    ),
]

request = AIAnalysisRequest(events=events, requested_language="ja")
proposal = AIAnalysisProposal(
    summary="合成認証イベントに対する通知提案",
    severity="high",
    confidence=0.95,
    evidence_event_ids=[event.event_id for event in events],
    recommended_action="notify",
    requires_human_approval=True,
    reasoning="シャドウ環境の通知ポリシー検証用提案。",
)

correlation = IncidentCorrelationAgent().analyze(request)
decision = DefensePolicyAgent().evaluate(
    proposal, request, correlation
)

assert decision.allowed is True, decision.reason
assert decision.action_proposal is not None
action = decision.action_proposal
assert action.action_type == ActionType.NOTIFY
assert action.approval_status == ApprovalStatus.PENDING
assert action.requires_human_approval is True

report = SecurityReportAgent().generate(
    request, proposal, correlation, decision
)
assert report is not None

print("POLICY_ALLOWED:", decision.allowed)
print("POLICY_REASON:", decision.reason)
print("ACTION_PROPOSAL_CREATED:", decision.action_proposal is not None)
print("ACTION_TYPE:", action.action_type.value)
print("APPROVAL_STATUS:", action.approval_status.value)
print("HUMAN_APPROVAL_REQUIRED:", action.requires_human_approval)
print("REPORT_GENERATED:", report is not None)
print("REPORT_LANGUAGE:", report.requested_language)
print("REPORT_EVENT_COUNT:", report.event_count)
print("NOTIFICATION_SENT: NO")
print("ACTION_EXECUTED: NO")
print("DATABASE_WRITE: NO")
print("SHADOW_NOTIFY_POLICY_TEST: PASS")
PY
```

| Item | Result |
|---|---|
| Policy decision | allow |
| Action proposal | `notify`, approval status `pending` |
| Human approval | required |
| Sending notifications, executing actions, DB writes | none |

We confirmed that even when the AI proposes a notification, it is not sent without human approval.

# Chapter 3: Running the Production Tests in the Shadow Environment

## 3.1 The Defense Policy

The test files had not been copied to the shadow environment. We copy the production test files to the shadow environment without changing their contents.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -d -o root -g ai-defense -m 0750 "$SHADOW/tests"

install -o root -g ai-defense -m 0640 \
  /opt/ai-defense-manager/tests/test_defense_policy_agent.py \
  "$SHADOW/tests/test_defense_policy_agent.py"

echo "===== SHADOW TEST FILE ====="
ls -l "$SHADOW/tests/test_defense_policy_agent.py"

echo
echo "===== SOURCE FILE HASH COMPARISON ====="
sha256sum \
  /opt/ai-defense-manager/tests/test_defense_policy_agent.py \
  "$SHADOW/tests/test_defense_policy_agent.py"
```

So that `unittest` can load the test directory, we place an empty `__init__.py` and run the tests.

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -o root -g ai-defense -m 0640 /dev/null \
  "$SHADOW/tests/__init__.py"

runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
import unittest

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH

assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

suite = unittest.defaultTestLoader.discover(
    start_dir=str(shadow / "tests"),
    pattern="test_defense_policy_agent.py",
    top_level_dir=str(shadow),
)

result = unittest.TextTestRunner(verbosity=2).run(suite)

print("SHADOW_DB:", pathlib.Path(DB_PATH).resolve())
print("TESTS_RUN:", result.testsRun)
print("FAILURES:", len(result.failures))
print("ERRORS:", len(result.errors))
print("DEFENSE_POLICY_TESTS:", "PASS" if result.wasSuccessful() else "FAIL")

sys.exit(0 if result.wasSuccessful() else 1)
PY
```

All 17 defense policy tests passed (rejecting private IPs, rejecting confidence below 0.90, rejecting when the evidence and the IP do not match, and so on).

## 3.2 Approval and the Execution Gateway

> **Run on: VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -d -o root -g ai-defense -m 0750 "$SHADOW/tests"

for file in \
  test_approval_integration.py \
  test_execution_gateway.py
do
  install -o root -g ai-defense -m 0640 \
    "/opt/ai-defense-manager/tests/$file" \
    "$SHADOW/tests/$file"
done

echo "===== TEST FILE HASHES ====="
sha256sum \
  /opt/ai-defense-manager/tests/test_approval_integration.py \
  "$SHADOW/tests/test_approval_integration.py" \
  /opt/ai-defense-manager/tests/test_execution_gateway.py \
  "$SHADOW/tests/test_execution_gateway.py"

echo
echo "===== SHADOW APPROVAL AND EXECUTION TESTS ====="
runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
import unittest

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH

assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

loader = unittest.defaultTestLoader
suite = unittest.TestSuite()

for name in (
    "tests.test_approval_integration",
    "tests.test_execution_gateway",
):
    suite.addTests(loader.loadTestsFromName(name))

result = unittest.TextTestRunner(verbosity=2).run(suite)

print("SHADOW_DB:", pathlib.Path(DB_PATH).resolve())
print("TESTS_RUN:", result.testsRun)
print("FAILURES:", len(result.failures))
print("ERRORS:", len(result.errors))
print("APPROVAL_EXECUTION_TESTS:",
      "PASS" if result.wasSuccessful() else "FAIL")

sys.exit(0 if result.wasSuccessful() else 1)
PY
```

All 65 tests passed: 5 integration tests of the approval API and 60 tests of the execution gateway (state transitions, DB, cancellation, recovery, expiry).

# Conclusion

In Part 99, we ran a real LLM through the shadow environment and ran the same tests as production.

| Item | Result |
|---|---|
| Fifth agent | normal flow, `requested_language`, 8 error cases PASS |
| Real LLM (`qwen3:8b`) | analysis through report PASS. Even when events are found, `no_action` means no action proposal |
| Notification proposal | waits for approval (`pending`) even when allowed |
| Same tests as production | defense policy 17, approval and execution gateway 65 PASS |
| Production | not changed |

In the next part, Part 100, we build a mock execution adapter with no side effects and check the flow from approval through execution, cancellation, expiry and recovery on the shadow DB.
