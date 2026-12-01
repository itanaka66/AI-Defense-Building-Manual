---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 72: Building the Defense Decision into the Orchestrator and Connecting It to the API"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 72 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". Up to Part 71 we built five agents: log analysis, threat analysis, event correlation, analysis orchestration and defense decision. Here we make them usable from the API.

1. Build the defense decision agent (`DefensePolicyAgent`) into the analysis orchestration agent (`SecurityAnalysisOrchestrator`)
2. Change how the analysis history is saved so that it is based on the **server-side defense decision**, not on the AI's proposal
3. Route the two analysis APIs through the orchestration agent and return the defense decision result in the response
4. Check authentication and the JSON shape with integration tests over HTTP

Defensive actions are not executed automatically. This part also does not write to the production DB, communicate with Wazuh or Ollama, or restart services.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root. When logged in as `aidefense`, become root with `sudo -i`)

# Chapter 1: Building the Defense Decision into the Orchestration Agent

## 1.1 Examining How the Orchestrator and the API Connect

> **Run on: VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: DEFENSE POLICY INTEGRATION DISCOVERY ====="

echo
echo "--- 1. Security analysis orchestrator ---"
sed -n '1,280p' "$ROOT/app/agents/security_analysis_orchestrator.py"

echo
echo "--- 2. Defense policy agent public interface ---"
sed -n '1,280p' "$ROOT/app/agents/defense_policy.py"

echo
echo "--- 3. Analysis API ---"
sed -n '1,300p' "$ROOT/app/api/analysis.py"

echo
echo "--- 4. Wazuh API ---"
sed -n '1,320p' "$ROOT/app/api/wazuh.py"

echo
echo "--- 5. Existing action schema ---"
sed -n '1,300p' "$ROOT/app/schemas/action.py"

echo
echo "--- 6. Existing analysis result and action references ---"
grep -R -n -E \
  'SecurityAnalysisResult|SecurityAnalysisOrchestrator|ActionProposal|DefensePolicyAgent|create_analysis|analyze_wazuh_events' \
  "$ROOT/app" --include='*.py' || true

echo
echo "DEFENSE_POLICY_INTEGRATION_DISCOVERY_COMPLETE"
```

Neither of the two current APIs (`/api/v1/analysis`, `/api/v1/wazuh/analyze`) went through the orchestration agent or the defense decision agent; both called `analyze_events()` directly. The orchestration agent also only returned the analysis proposal and the correlation result, and made no defense decision. So first we add the defense decision inside the orchestration agent.

```text
AIAnalysisRequest
      |
      v
SecurityAnalysisOrchestrator
      |
      +-- IncidentCorrelationAgent
      |
      +-- ThreatAnalysisAgent
      |
      +-- DefensePolicyAgent
              |
              v
      SecurityAnalysisResult
        ├── proposal
        ├── correlation
        └── policy_decision
```

> **Run on: VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: ORCHESTRATOR INTEGRATION TEST DISCOVERY ====="

echo
echo "--- 1. Existing orchestrator tests ---"
sed -n '1,360p' "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "--- 2. Threat analysis agent ---"
sed -n '1,280p' "$ROOT/app/agents/threat_analysis.py"

echo
echo "--- 3. Analysis proposal schema ---"
sed -n '1,300p' "$ROOT/app/schemas/analysis_proposal.py"

echo
echo "--- 4. Current orchestrator metadata ---"
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/agents/security_analysis_orchestrator.py" \
  "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "ORCHESTRATOR_INTEGRATION_TEST_DISCOVERY_COMPLETE"
```

## 1.2 Building It In

Only the following two files change.

| File | Change |
|---|---|
| `app/agents/security_analysis_orchestrator.py` | accepts a `DefensePolicyAgent` and calls `evaluate()` after the analysis |
| `tests/test_security_analysis_orchestrator.py` | adds tests for the defense decision allowing and rejecting, how exceptions propagate, and call counts |

The orchestration agent's result (`SecurityAnalysisResult`) now holds three things: `proposal` (the AI's analysis proposal), `correlation` (the correlation result) and `policy_decision` (the defense decision result). Even if the defense decision rejects, the AI's analysis result is kept. `TEMPORARY_BLOCK_IP` remains a proposal awaiting approval.

> **Run on: VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager
test "$(id -u)" -eq 0

cat > "$ROOT/app/agents/security_analysis_orchestrator.py" <<'PY'
"""Coordinate security analysis, incident correlation, and defense policy."""

from dataclasses import dataclass

from app.agents.defense_policy import (
    DefensePolicyAgent,
    DefensePolicyDecision,
)
from app.agents.incident_correlation import (
    IncidentCorrelationAgent,
    IncidentCorrelationResult,
)
from app.agents.threat_analysis import ThreatAnalysisAgent
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal


@dataclass(frozen=True, slots=True)
class SecurityAnalysisResult:
    """Combined AI analysis, correlation, and server policy results."""

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResult
    policy_decision: DefensePolicyDecision


class SecurityAnalysisOrchestrator:
    """Coordinate analysis and policy evaluation without taking action."""

    def __init__(
        self,
        correlation_agent: IncidentCorrelationAgent | None = None,
        threat_agent: ThreatAnalysisAgent | None = None,
        defense_policy_agent: DefensePolicyAgent | None = None,
    ) -> None:
        self._correlation_agent = (
            correlation_agent or IncidentCorrelationAgent()
        )
        self._threat_agent = threat_agent or ThreatAnalysisAgent()
        self._defense_policy_agent = (
            defense_policy_agent or DefensePolicyAgent()
        )

    async def analyze(
        self,
        request: AIAnalysisRequest,
    ) -> SecurityAnalysisResult:
        """Analyze events, correlate incidents, and evaluate server policy."""
        correlation = self._correlation_agent.analyze(request)

        proposal = await self._threat_agent.analyze(request)

        policy_decision = self._defense_policy_agent.evaluate(
            proposal,
            request,
            correlation,
        )

        return SecurityAnalysisResult(
            proposal=proposal,
            correlation=correlation,
            policy_decision=policy_decision,
        )
PY

cat > "$ROOT/tests/test_security_analysis_orchestrator.py" <<'PY'
"""Unit tests for SecurityAnalysisOrchestrator."""

import unittest
from unittest.mock import AsyncMock, Mock

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
from app.agents.security_analysis_orchestrator import (
    SecurityAnalysisOrchestrator,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


def make_request() -> AIAnalysisRequest:
    event = SecurityEvent(
        source="wazuh",
        severity="low",
        event_category="authentication",
        event_summary="Synthetic orchestrator test event",
    )
    return AIAnalysisRequest(events=[event])


def make_proposal(request: AIAnalysisRequest) -> AIAnalysisProposal:
    return AIAnalysisProposal(
        summary="Synthetic test analysis",
        severity="low",
        confidence=0.8,
        evidence_event_ids=[request.events[0].event_id],
        recommended_action=RecommendedAction.NO_ACTION,
        reasoning="Synthetic unit-test reasoning",
    )


class TestSecurityAnalysisOrchestrator(unittest.IsolatedAsyncioTestCase):
    def setUp(self) -> None:
        self.request = make_request()
        self.proposal = make_proposal(self.request)
        self.correlation_result = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.request.events[0].event_id,),
        )
        self.policy_decision = DefensePolicyDecision(
            allowed=True,
            reason="no action required",
            action_proposal=None,
        )

        self.correlation_agent = Mock()
        self.correlation_agent.analyze.return_value = self.correlation_result

        self.threat_agent = Mock()
        self.threat_agent.analyze = AsyncMock(return_value=self.proposal)

        self.defense_policy_agent = Mock()
        self.defense_policy_agent.evaluate.return_value = self.policy_decision

        self.orchestrator = SecurityAnalysisOrchestrator(
            correlation_agent=self.correlation_agent,
            threat_agent=self.threat_agent,
            defense_policy_agent=self.defense_policy_agent,
        )

    async def test_returns_analysis_correlation_and_policy_decision(self):
        result = await self.orchestrator.analyze(self.request)

        self.assertIs(result.proposal, self.proposal)
        self.assertIs(result.correlation, self.correlation_result)
        self.assertIs(result.policy_decision, self.policy_decision)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_awaited_once_with(self.request)
        self.defense_policy_agent.evaluate.assert_called_once_with(
            self.proposal,
            self.request,
            self.correlation_result,
        )

    async def test_propagates_threat_analysis_failure(self):
        self.threat_agent.analyze.side_effect = RuntimeError(
            "synthetic threat analysis failure"
        )

        with self.assertRaisesRegex(
            RuntimeError, "synthetic threat analysis failure"
        ):
            await self.orchestrator.analyze(self.request)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_awaited_once_with(self.request)
        self.defense_policy_agent.evaluate.assert_not_called()

    async def test_propagates_correlation_failure_without_ai_or_policy_call(self):
        self.correlation_agent.analyze.side_effect = ValueError(
            "synthetic correlation failure"
        )

        with self.assertRaisesRegex(
            ValueError, "synthetic correlation failure"
        ):
            await self.orchestrator.analyze(self.request)

        self.correlation_agent.analyze.assert_called_once_with(self.request)
        self.threat_agent.analyze.assert_not_awaited()
        self.defense_policy_agent.evaluate.assert_not_called()

    async def test_calls_threat_agent_only_once(self):
        await self.orchestrator.analyze(self.request)

        self.threat_agent.analyze.assert_awaited_once()
        self.assertEqual(self.threat_agent.analyze.await_count, 1)

    async def test_policy_rejection_is_returned_without_action(self):
        rejected = DefensePolicyDecision(
            allowed=False,
            reason="synthetic policy rejection",
            action_proposal=None,
        )
        self.defense_policy_agent.evaluate.return_value = rejected

        result = await self.orchestrator.analyze(self.request)

        self.assertIs(result.policy_decision, rejected)
        self.assertFalse(result.policy_decision.allowed)
        self.assertIsNone(result.policy_decision.action_proposal)

    async def test_propagates_policy_evaluation_failure(self):
        self.defense_policy_agent.evaluate.side_effect = RuntimeError(
            "synthetic policy failure"
        )

        with self.assertRaisesRegex(RuntimeError, "synthetic policy failure"):
            await self.orchestrator.analyze(self.request)

        self.threat_agent.analyze.assert_awaited_once_with(self.request)
        self.defense_policy_agent.evaluate.assert_called_once_with(
            self.proposal,
            self.request,
            self.correlation_result,
        )


if __name__ == "__main__":
    unittest.main()
PY

chown root:ai-defense "$ROOT/app/agents/security_analysis_orchestrator.py"
chmod 0640 "$ROOT/app/agents/security_analysis_orchestrator.py"
chown root:root "$ROOT/tests/test_security_analysis_orchestrator.py"
chmod 0640 "$ROOT/tests/test_security_analysis_orchestrator.py"

echo "===== VM230: ORCHESTRATOR INTEGRATION TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  test_security_analysis_orchestrator \
  -v 2>/dev/null || \
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_security_analysis_orchestrator.py' -v

echo
echo "===== VM230: FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== CHANGED FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  "$ROOT/app/agents/security_analysis_orchestrator.py" \
  "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "ORCHESTRATOR_POLICY_INTEGRATION_COMPLETE"
```

| Item checked | Result |
|---|---|
| Orchestration agent tests | 6 passed |
| All tests | 34 passed |
| Processing order | correlation → AI threat analysis → defense decision |
| Defense decision rejections and exceptions in each step | propagate correctly |

# Chapter 2: Examining the API and How History Is Saved

## 2.1 The API and the Shape of the Response

> **Run on: VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: API INTEGRATION DISCOVERY ====="

echo
echo "--- 1. Analysis API ---"
sed -n '1,260p' "$ROOT/app/api/analysis.py"

echo
echo "--- 2. Wazuh API ---"
sed -n '1,300p' "$ROOT/app/api/wazuh.py"

echo
echo "--- 3. Analysis response schemas ---"
grep -R -n -E 'AIAnalysisProposal|SecurityAnalysisResult|response_model|ActionProposal' \
  "$ROOT/app/schemas" "$ROOT/app/api" --include='*.py' \
  | head -200

echo
echo "--- 4. Router registration ---"
grep -n -E 'include_router|analysis_router|wazuh_router' \
  "$ROOT/app/main.py"

echo
echo "--- 5. Analysis persistence call sites (source only) ---"
grep -R -n -E 'save_analysis|analyze_events\(' \
  "$ROOT/app" --include='*.py' \
  | head -200

echo
echo "API_INTEGRATION_DISCOVERY_COMPLETE"
```

Both APIs returned an `AIAnalysisProposal` and saved only the AI's proposal in the history. If we only called the orchestration agent, we could keep the current response shape, but then the defense decision result (whether it was allowed or rejected) would not reach API users. In the original build we chose **a method that shows the defense decision result to API users, even at the cost of changing the response shape**.

> **Run on: VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: API TEST AND SCHEMA DISCOVERY ====="

echo
echo "--- 1. API-related test files ---"
find "$ROOT/tests" -maxdepth 2 -type f \
  \( -iname '*api*' -o -iname '*analysis*' -o -iname '*wazuh*' \) \
  -printf '%p\n' | sort

echo
echo "--- 2. References to analysis API routes and handlers in tests ---"
grep -R -n -E '/api/v1/analysis|/api/v1/wazuh/analyze|create_analysis|analyze_wazuh_events|TestClient|ASGITransport' \
  "$ROOT/tests" --include='*.py' || true

echo
echo "--- 3. Analysis proposal schema ---"
sed -n '1,260p' "$ROOT/app/schemas/analysis_proposal.py"

echo
echo "--- 4. Action proposal schema ---"
sed -n '1,280p' "$ROOT/app/schemas/action.py"

echo
echo "--- 5. Defense policy decision definitions ---"
sed -n '1,300p' "$ROOT/app/agents/defense_policy.py"

echo
echo "--- 6. Correlation result definitions ---"
sed -n '1,260p' "$ROOT/app/agents/incident_correlation.py"

echo
echo "--- 7. Installed test and web framework versions ---"
"$ROOT/venv/bin/python" - <<'PY'
from importlib.metadata import PackageNotFoundError, version

for package in ("fastapi", "httpx", "pydantic", "starlette"):
    try:
        print(f"{package}={version(package)}")
    except PackageNotFoundError:
        print(f"{package}=NOT_INSTALLED")
PY

echo
echo "API_TEST_AND_SCHEMA_DISCOVERY_COMPLETE"
```

The response takes the following shape. Rather than exposing the internal Python dataclass as is, it is converted to a Pydantic schema dedicated to the API.

```json
{
  "proposal": {},
  "correlation": {
    "clusters": [],
    "uncorrelated_event_ids": []
  },
  "policy_decision": {
    "allowed": false,
    "reason": "IP blocking requires high or critical severity",
    "action_proposal": null
  }
}
```

> **Run on: VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: API TEST SAFETY DISCOVERY ====="

echo
echo "--- 1. Application initialization and lifespan ---"
sed -n '1,180p' "$ROOT/app/main.py"

echo
echo "--- 2. API authentication dependency ---"
sed -n '1,260p' "$ROOT/app/core/api_auth.py"

echo
echo "--- 3. Analysis history function signature and implementation ---"
sed -n '1,190p' "$ROOT/app/services/analysis_history.py"

echo
echo "--- 4. Existing test conventions ---"
sed -n '1,240p' "$ROOT/tests/test_security_analysis_orchestrator.py"

echo
echo "--- 5. Test dependencies in requirements lock ---"
cat "$ROOT/requirements.lock"

echo
echo "--- 6. API router imports and dependency side effects ---"
grep -R -n -E 'lifespan|startup|on_event|create_engine|sqlite3.connect|httpx.AsyncClient' \
  "$ROOT/app/main.py" "$ROOT/app/core" "$ROOT/app/api" \
  --include='*.py' | head -180

echo
echo "API_TEST_SAFETY_DISCOVERY_COMPLETE"
```

There were no existing API tests. FastAPI's startup processing (lifespan) initializes the DB and the API token store, so the tests do not run it, and authentication is also replaced.

## 2.2 The Problem with Saving History

> **Run on: VM 230**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-manager

echo "===== VM230: ANALYSIS HISTORY POLICY SAFETY ====="

echo
echo "--- 1. Complete save_analysis implementation ---"
sed -n '303,470p' "$ROOT/app/services/analysis_history.py"

echo
echo "--- 2. Analysis history tests ---"
find "$ROOT/tests" -maxdepth 1 -type f -name '*.py' -print | sort
grep -R -n -E 'save_analysis|action_proposals|analysis_runs' \
  "$ROOT/tests" --include='*.py' || true

echo
echo "--- 3. Action proposal status handling in application source ---"
grep -R -n -E 'approval_status|action_proposals|not_required|pending|rejected' \
  "$ROOT/app" --include='*.py' | head -200

echo
echo "ANALYSIS_HISTORY_POLICY_SAFETY_DISCOVERY_COMPLETE"
```

```bash
ROOT=/opt/ai-defense-manager

echo "===== ACTION HISTORY SCHEMA CONSTRAINTS ====="
nl -ba "$ROOT/app/services/analysis_history.py" | sed -n '1,110p'
echo
echo "===== ACTION AND APPROVAL SCHEMA ====="
nl -ba "$ROOT/app/schemas/action.py" | sed -n '1,120p'
echo
echo "===== HISTORY MODULE END ====="
nl -ba "$ROOT/app/services/analysis_history.py" | sed -n '220,240p'
```

The current `save_analysis()` set `action_proposals.status` and `action_approvals.decision` to `pending` (awaiting approval) whenever the recommended action was not `NO_ACTION`, **regardless of the defense decision result**. Even if the defense decision rejected IP blocking, it remained in the history as awaiting approval.

On the other hand, the table constraints had no rule that prevented `rejected` in `status` or `decision`. Without changing the tables, it can be saved in the following three ways.

| State | `action_proposals.status` | `action_approvals.decision` |
|---|---|---|
| Defense decision allows, with an action | `pending` | `pending` |
| Defense decision rejects | `rejected` | `rejected` |
| `NO_ACTION` | `not_required` | `not_required` |

## 2.3 Checking Compatibility

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager

echo "===== 1. SECURITY ANALYSIS ORCHESTRATOR ====="
sed -n '1,260p' "$ROOT/app/agents/security_analysis_orchestrator.py"

echo
echo "===== 2. ANALYSIS API ====="
sed -n '1,240p' "$ROOT/app/api/analysis.py"

echo
echo "===== 3. WAZUH API ====="
sed -n '1,280p' "$ROOT/app/api/wazuh.py"

echo
echo "===== 4. REQUEST AND PROPOSAL SCHEMAS ====="
sed -n '1,240p' "$ROOT/app/schemas/analysis.py"
sed -n '1,240p' "$ROOT/app/schemas/analysis_proposal.py"
sed -n '1,180p' "$ROOT/app/schemas/wazuh.py"

echo
echo "===== 5. APPLICATION ROUTER AND AUTH SETUP ====="
sed -n '1,180p' "$ROOT/app/main.py"
sed -n '1,220p' "$ROOT/app/core/api_auth.py"

echo
echo "IMPLEMENTATION_COMPATIBILITY_DISCOVERY_COMPLETE"
```

# Chapter 3: Saving History and the Response Schema (Stage 1)

The implementation is split into two stages. In stage 1, we create and change the following three files and check them with tests that do not use the DB.

- New: `app/schemas/security_analysis_response.py`
- Changed: `app/services/analysis_history.py`
- New: `tests/test_analysis_history_policy.py`

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager

cd "$ROOT"

echo "===== PHASE 1: RESPONSE SCHEMA ====="
cat > app/schemas/security_analysis_response.py <<'PY'
from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict

from app.schemas.action import ActionProposal
from app.schemas.analysis_proposal import AIAnalysisProposal


class IncidentClusterResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    agent_id: str
    event_category: str
    event_ids: tuple[UUID, ...]
    started_at: datetime
    ended_at: datetime


class IncidentCorrelationResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    clusters: tuple[IncidentClusterResponse, ...]
    uncorrelated_event_ids: tuple[UUID, ...]


class DefensePolicyDecisionResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    allowed: bool
    reason: str
    action_proposal: ActionProposal | None = None


class SecurityAnalysisResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResponse
    policy_decision: DefensePolicyDecisionResponse
PY

echo "===== PHASE 1: POLICY-AWARE HISTORY SAVE ====="
python3 - <<'PY'
from pathlib import Path

path = Path("app/services/analysis_history.py")
source = path.read_text()

source = source.replace(
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n",
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n"
    "from app.agents.defense_policy import DefensePolicyDecision\n"
    "from app.schemas.action import ActionProposal\n",
)

start = source.index("def save_analysis(")
source = source[:start] + '''def save_analysis(
    request: AIAnalysisRequest,
    proposal: AIAnalysisProposal,
    policy_decision: DefensePolicyDecision,
) -> str:
    event_ids = {event.event_id for event in request.events}

    if not set(proposal.evidence_event_ids).issubset(event_ids):
        raise ValueError("Proposal contains unknown evidence event IDs")

    if not isinstance(policy_decision, DefensePolicyDecision):
        raise TypeError("A server policy decision is required")

    is_no_action = proposal.recommended_action.value == "no_action"
    action_proposal = policy_decision.action_proposal

    if is_no_action:
        if not policy_decision.allowed or action_proposal is not None:
            raise ValueError("NO_ACTION must not produce a rejected or executable action")
    elif policy_decision.allowed:
        if not isinstance(action_proposal, ActionProposal):
            raise ValueError("An allowed action requires a server-generated action proposal")
        if action_proposal.source_analysis_id != request.request_id:
            raise ValueError("Action proposal references a different analysis request")
        if action_proposal.action_type.value != proposal.recommended_action.value:
            raise ValueError("Action proposal type does not match the AI recommendation")
        if not set(action_proposal.evidence_event_ids).issubset(event_ids):
            raise ValueError("Action proposal contains unknown evidence event IDs")
        if not action_proposal.requires_human_approval:
            raise ValueError("Human approval is mandatory for every action")
    elif action_proposal is not None:
        raise ValueError("A rejected policy decision cannot contain an executable action")

    run_id = str(uuid4())
    proposal_id = str(uuid4())
    now = datetime.now(timezone.utc).isoformat()

    safe_summary = sanitize_analysis_text(proposal.summary, 2000)
    safe_reasoning = sanitize_analysis_text(proposal.reasoning, 4000)

    if is_no_action:
        proposal_status = "not_required"
        approval_decision = "not_required"
        requires_approval = 0
    elif policy_decision.allowed:
        proposal_status = "pending"
        approval_decision = "pending"
        requires_approval = 1
    else:
        proposal_status = "rejected"
        approval_decision = "rejected"
        requires_approval = 1

    # For accepted actions, persist only the server-generated ActionProposal.
    # For rejected recommendations, persist a non-executable rejected record.
    if action_proposal is not None:
        action_type = action_proposal.action_type.value
        target_ip = action_proposal.target_ip
        ttl_seconds = action_proposal.ttl_seconds
    else:
        action_type = proposal.recommended_action.value
        target_ip = None if is_no_action else proposal.target_ip
        ttl_seconds = None if is_no_action else proposal.ttl_seconds

    with _connection() as conn:
        conn.execute("BEGIN IMMEDIATE")

        conn.execute(
            """
            INSERT INTO analysis_runs (
                run_id, request_id, created_at, severity, confidence, summary,
                recommended_action, reasoning, evidence_count, status
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'completed')
            """,
            (
                run_id,
                str(request.request_id),
                now,
                proposal.severity,
                proposal.confidence,
                safe_summary,
                proposal.recommended_action.value,
                safe_reasoning,
                len(request.events),
            ),
        )

        for event in request.events:
            conn.execute(
                """
                INSERT INTO analysis_evidence (
                    run_id, event_id, source, observed_at,
                    severity, rule_id, event_summary
                ) VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    run_id,
                    str(event.event_id),
                    event.source,
                    event.observed_at.isoformat(),
                    event.severity,
                    event.rule_id,
                    sanitize_event_summary(event.event_summary),
                ),
            )

        conn.execute(
            """
            INSERT INTO action_proposals (
                proposal_id, run_id, action_type, target_ip,
                ttl_seconds, requires_human_approval,
                status, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                proposal_id,
                run_id,
                action_type,
                target_ip,
                ttl_seconds,
                requires_approval,
                proposal_status,
                now,
            ),
        )

        conn.execute(
            """
            INSERT INTO action_approvals (
                approval_id, proposal_id, decision
            ) VALUES (?, ?, ?)
            """,
            (
                str(uuid4()),
                proposal_id,
                approval_decision,
            ),
        )

        conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES (?, 'ai-defense-manager', 'analysis_created',
                      'analysis_run', ?)
            """,
            (now, run_id),
        )

    return run_id
'''
path.write_text(source)
PY

echo "===== PHASE 1: HISTORY POLICY TESTS ====="
cat > tests/test_analysis_history_policy.py <<'PY'
import sqlite3
import unittest
from contextlib import contextmanager
from datetime import datetime, timezone
from types import SimpleNamespace
from unittest.mock import patch
from uuid import uuid4

from app.agents.defense_policy import DefensePolicyDecision
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis_proposal import RecommendedAction
from app.services.analysis_history import SCHEMA, save_analysis


class TestAnalysisHistoryPolicy(unittest.TestCase):
    def setUp(self):
        self.request_id = uuid4()
        self.event_id = uuid4()
        self.event = SimpleNamespace(
            event_id=self.event_id,
            source="internal",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            rule_id="test-rule",
            event_summary="test event",
        )
        self.request = SimpleNamespace(
            request_id=self.request_id,
            events=[self.event],
        )
        self.proposal = SimpleNamespace(
            summary="test summary",
            severity="high",
            confidence=0.95,
            recommended_action=RecommendedAction.NOTIFY,
            reasoning="test reasoning",
            evidence_event_ids=[self.event_id],
            target_ip=None,
            ttl_seconds=None,
        )

        self.connection = sqlite3.connect(":memory:")
        self.connection.row_factory = sqlite3.Row
        self.connection.execute("PRAGMA foreign_keys = ON")
        self.connection.executescript(SCHEMA)

        @contextmanager
        def fake_connection():
            try:
                with self.connection:
                    yield self.connection
            except Exception:
                raise

        self.connection_context = fake_connection

    def tearDown(self):
        self.connection.close()

    def rows(self, table):
        return self.connection.execute(
            f"SELECT * FROM {table}"
        ).fetchall()

    def test_allowed_action_is_saved_pending_with_human_approval(self):
        action = ActionProposal(
            source_analysis_id=self.request_id,
            action_type=ActionType.NOTIFY,
            evidence_event_ids=[self.event_id],
            requires_human_approval=True,
        )
        decision = DefensePolicyDecision(
            allowed=True,
            reason="Policy allows notification",
            action_proposal=action,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            run_id = save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]
        self.assertEqual(proposal["run_id"], run_id)
        self.assertEqual(proposal["status"], "pending")
        self.assertEqual(proposal["requires_human_approval"], 1)
        self.assertEqual(approval["decision"], "pending")

    def test_rejected_action_is_never_saved_as_pending(self):
        decision = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected this action",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]
        self.assertEqual(proposal["status"], "rejected")
        self.assertEqual(proposal["requires_human_approval"], 1)
        self.assertEqual(approval["decision"], "rejected")

    def test_no_action_is_saved_as_not_required(self):
        self.proposal.recommended_action = RecommendedAction.NO_ACTION
        self.proposal.target_ip = None
        self.proposal.ttl_seconds = None
        decision = DefensePolicyDecision(
            allowed=True,
            reason="No action required",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]
        self.assertEqual(proposal["status"], "not_required")
        self.assertEqual(proposal["requires_human_approval"], 0)
        self.assertEqual(approval["decision"], "not_required")

    def test_allowed_action_without_server_proposal_is_rejected(self):
        decision = DefensePolicyDecision(
            allowed=True,
            reason="Invalid decision",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            with self.assertRaises(ValueError):
                save_analysis(self.request, self.proposal, decision)

        self.assertEqual(self.rows("analysis_runs"), [])
        self.assertEqual(self.rows("action_proposals"), [])

    def test_rejected_decision_cannot_carry_executable_action(self):
        action = ActionProposal(
            source_analysis_id=self.request_id,
            action_type=ActionType.NOTIFY,
            evidence_event_ids=[self.event_id],
            requires_human_approval=True,
        )
        decision = DefensePolicyDecision(
            allowed=False,
            reason="Rejected",
            action_proposal=action,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            with self.assertRaises(ValueError):
                save_analysis(self.request, self.proposal, decision)

        self.assertEqual(self.rows("analysis_runs"), [])


if __name__ == "__main__":
    unittest.main()
PY

echo "===== PHASE 1: STATIC CHECKS ====="
python3 -m py_compile \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  tests/test_analysis_history_policy.py

echo "===== PHASE 1: NEW TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_analysis_history_policy -v

echo "===== PHASE 1: FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  tests/test_analysis_history_policy.py

echo "PHASE_1_COMPLETE"
```

All 5 new history tests passed.

- Defense decision allows: saved as `pending`
- Defense decision rejects: saved as `rejected`
- `NO_ACTION`: saved as `not_required`
- Allowed but there is no server-created action proposal: rejected before saving
- Rejected but an executable action proposal is attached: rejected before saving

# Chapter 4: Routing the API Through the Orchestration Agent (Stage 2)

## 4.1 Kinds of Errors

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager

echo "===== AGENT ERROR TYPES ====="
grep -n -E 'class .*Error|raise .*Error' \
  "$ROOT/app/agents/threat_analysis.py" \
  "$ROOT/app/agents/incident_correlation.py" \
  "$ROOT/app/agents/defense_policy.py"

echo
echo "===== CORRELATION RESULT DEFINITIONS ====="
sed -n '1,240p' "$ROOT/app/agents/incident_correlation.py"

echo
echo "===== THREAT ANALYSIS ERROR HANDLING ====="
sed -n '1,200p' "$ROOT/app/agents/threat_analysis.py"

echo
echo "===== EXISTING API TEST CONVENTIONS ====="
find "$ROOT/tests" -maxdepth 1 -type f -name 'test_*.py' -printf '%f\n' | sort
grep -R -n -E 'ASGITransport|AsyncClient|HTTPException|response_model|SecurityAnalysisOrchestrator' \
  "$ROOT/tests" --include='*.py' || true

echo "PHASE_2_COMPATIBILITY_CHECK_COMPLETE"
```

Errors are divided as follows.

| Failure | HTTP |
|---|---|
| AI analysis or evidence verification failure | 502 |
| Correlation validation failure for the input events | 422 |
| Failure to fetch from Wazuh | 502 |
| Failure to save history | 503 |

## 4.2 Changing the Two APIs

Three files change: `app/api/analysis.py`, `app/api/wazuh.py` and `tests/test_security_analysis_api.py`. The API tests call the endpoint functions directly and replace the orchestration agent, history saving and fetching from Wazuh with stand-ins.

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== PHASE 2: RESPONSE CONVERSION ====="
python3 - <<'PY'
from pathlib import Path

path = Path("app/schemas/security_analysis_response.py")
source = path.read_text()
source = source.replace(
    "from uuid import UUID\n",
    "from uuid import UUID\nfrom typing import Any\n",
)
source = source.replace(
    "class SecurityAnalysisResponse(BaseModel):\n"
    "    model_config = ConfigDict(extra=\"forbid\")\n\n"
    "    proposal: AIAnalysisProposal\n"
    "    correlation: IncidentCorrelationResponse\n"
    "    policy_decision: DefensePolicyDecisionResponse\n",
    """class SecurityAnalysisResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    proposal: AIAnalysisProposal
    correlation: IncidentCorrelationResponse
    policy_decision: DefensePolicyDecisionResponse

    @classmethod
    def from_result(cls, result: Any) -> "SecurityAnalysisResponse":
        correlation = IncidentCorrelationResponse(
            clusters=[
                IncidentClusterResponse(
                    agent_id=cluster.agent_id,
                    event_category=cluster.event_category,
                    event_ids=list(cluster.event_ids),
                    started_at=cluster.started_at,
                    ended_at=cluster.ended_at,
                )
                for cluster in result.correlation.clusters
            ],
            uncorrelated_event_ids=list(
                result.correlation.uncorrelated_event_ids
            ),
        )
        policy_decision = DefensePolicyDecisionResponse(
            allowed=result.policy_decision.allowed,
            reason=result.policy_decision.reason,
            action_proposal=result.policy_decision.action_proposal,
        )
        return cls(
            proposal=result.proposal,
            correlation=correlation,
            policy_decision=policy_decision,
        )
""",
)
path.write_text(source)
PY

echo "===== PHASE 2: ANALYSIS API ====="
cat > app/api/analysis.py <<'PY'
import asyncio
import sqlite3

from fastapi import APIRouter, Depends, HTTPException

from app.agents.incident_correlation import IncidentCorrelationError
from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.agents.threat_analysis import ThreatAnalysisError
from app.core.api_auth import require_scope
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_analysis_response import SecurityAnalysisResponse
from app.services.ai_analysis import AIAnalysisError
from app.services.analysis_history import save_analysis

router = APIRouter(prefix="/api/v1", tags=["AI Analysis"])


@router.post(
    "/analysis",
    response_model=SecurityAnalysisResponse,
    dependencies=[Depends(require_scope("analyze"))],
)
async def create_analysis(
    request: AIAnalysisRequest,
) -> SecurityAnalysisResponse:
    try:
        result = await SecurityAnalysisOrchestrator().analyze(request)
    except (AIAnalysisError, ThreatAnalysisError) as exc:
        raise HTTPException(
            status_code=502,
            detail="AI analysis failed or returned an invalid response",
        ) from exc
    except IncidentCorrelationError as exc:
        raise HTTPException(
            status_code=422,
            detail="Security events failed correlation validation",
        ) from exc

    try:
        await asyncio.to_thread(
            save_analysis,
            request,
            result.proposal,
            result.policy_decision,
        )
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Analysis succeeded but history could not be saved",
        ) from exc
    except (TypeError, ValueError) as exc:
        raise HTTPException(
            status_code=500,
            detail="Analysis completed but policy-safe history validation failed",
        ) from exc

    return SecurityAnalysisResponse.from_result(result)
PY

echo "===== PHASE 2: WAZUH API ====="
cat > app/api/wazuh.py <<'PY'
import asyncio
import sqlite3

from fastapi import APIRouter, Depends, HTTPException, Query

from app.agents.incident_correlation import IncidentCorrelationError
from app.agents.security_analysis_orchestrator import SecurityAnalysisOrchestrator
from app.agents.threat_analysis import ThreatAnalysisError
from app.core.api_auth import require_scope
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.security_event import SecurityEvent
from app.schemas.security_analysis_response import SecurityAnalysisResponse
from app.schemas.wazuh import WazuhAnalysisRequest
from app.services.ai_analysis import AIAnalysisError
from app.services.analysis_history import save_analysis
from app.services.wazuh_relay import WazuhRelayError, fetch_wazuh_events

router = APIRouter(prefix="/api/v1/wazuh", tags=["Wazuh"])


@router.get(
    "/events",
    response_model=list[SecurityEvent],
    dependencies=[Depends(require_scope("read"))],
)
async def get_wazuh_events(
    limit: int = Query(default=50, ge=1, le=100),
    since_minutes: int = Query(default=60, ge=1, le=1440),
) -> list[SecurityEvent]:
    try:
        return await fetch_wazuh_events(
            limit=limit,
            since_minutes=since_minutes,
        )
    except WazuhRelayError as exc:
        raise HTTPException(
            status_code=502,
            detail="Wazuh alert retrieval or validation failed",
        ) from exc


@router.post(
    "/analyze",
    response_model=SecurityAnalysisResponse,
    dependencies=[Depends(require_scope("analyze"))],
)
async def analyze_wazuh_events(
    request: WazuhAnalysisRequest,
) -> SecurityAnalysisResponse:
    try:
        events = await fetch_wazuh_events(
            limit=request.limit,
            since_minutes=request.since_minutes,
        )

        if not events:
            raise HTTPException(
                status_code=404,
                detail="No Wazuh alerts found in the requested time range",
            )

        analysis_request = AIAnalysisRequest(
            events=events,
            analysis_context=request.analysis_context,
            requested_language=request.requested_language,
        )

        result = await SecurityAnalysisOrchestrator().analyze(analysis_request)

    except WazuhRelayError as exc:
        raise HTTPException(
            status_code=502,
            detail="Wazuh alert retrieval or validation failed",
        ) from exc
    except (AIAnalysisError, ThreatAnalysisError) as exc:
        raise HTTPException(
            status_code=502,
            detail="AI analysis failed or returned an invalid response",
        ) from exc
    except IncidentCorrelationError as exc:
        raise HTTPException(
            status_code=422,
            detail="Security events failed correlation validation",
        ) from exc

    try:
        await asyncio.to_thread(
            save_analysis,
            analysis_request,
            result.proposal,
            result.policy_decision,
        )
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Analysis succeeded but history could not be saved",
        ) from exc
    except (TypeError, ValueError) as exc:
        raise HTTPException(
            status_code=500,
            detail="Analysis completed but policy-safe history validation failed",
        ) from exc

    return SecurityAnalysisResponse.from_result(result)
PY

echo "===== PHASE 2: API TESTS ====="
cat > tests/test_security_analysis_api.py <<'PY'
import unittest
from datetime import datetime, timezone
from types import SimpleNamespace
from unittest.mock import AsyncMock, patch
from uuid import uuid4

from fastapi import HTTPException

from app.agents.incident_correlation import (
    IncidentCorrelationError,
    IncidentCorrelationResult,
)
from app.agents.security_analysis_orchestrator import SecurityAnalysisResult
from app.agents.threat_analysis import ThreatAnalysisError
from app.schemas.action import ActionProposal, ActionType
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_event import SecurityEvent
from app.schemas.wazuh import WazuhAnalysisRequest
from app.api.analysis import create_analysis
from app.api.wazuh import analyze_wazuh_events


def make_event():
    return SecurityEvent(
        event_id=uuid4(),
        source="internal",
        observed_at=datetime.now(timezone.utc),
        severity="high",
        event_summary="test event",
        agent_id="agent-test",
        event_category="authentication",
    )


def make_result(event_id, request_id):
    proposal = AIAnalysisProposal(
        summary="Test analysis",
        severity="high",
        confidence=0.95,
        evidence_event_ids=[event_id],
        recommended_action=RecommendedAction.NOTIFY,
        reasoning="Test reasoning",
    )
    action = ActionProposal(
        source_analysis_id=request_id,
        action_type=ActionType.NOTIFY,
        evidence_event_ids=[event_id],
        requires_human_approval=True,
    )
    return SecurityAnalysisResult(
        proposal=proposal,
        correlation=IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(event_id,),
        ),
        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
    )


class TestSecurityAnalysisAPI(unittest.IsolatedAsyncioTestCase):
    async def test_analysis_api_returns_policy_and_correlation(self):
        event = make_event()
        request = SimpleNamespace(events=[event], request_id=uuid4())
        result = make_result(event.event_id, request.request_id)
        orchestrator = SimpleNamespace(analyze=AsyncMock(return_value=result))

        with (
            patch(
                "app.api.analysis.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch(
                "app.api.analysis.asyncio.to_thread",
                new=AsyncMock(return_value="history-id"),
            ),
            patch("app.api.analysis.save_analysis") as save,
        ):
            response = await create_analysis(request)

        self.assertTrue(response.policy_decision.allowed)
        self.assertEqual(
            response.policy_decision.reason,
            "Policy permits notification",
        )
        self.assertEqual(
            response.policy_decision.action_proposal.action_type,
            ActionType.NOTIFY,
        )
        self.assertEqual(
            response.correlation.uncorrelated_event_ids,
            [event.event_id],
        )
        save.assert_not_called()

    async def test_analysis_api_maps_correlation_error_to_422(self):
        request = SimpleNamespace(events=[], request_id=uuid4())
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(
                side_effect=IncidentCorrelationError("invalid events")
            )
        )

        with patch(
            "app.api.analysis.SecurityAnalysisOrchestrator",
            return_value=orchestrator,
        ):
            with self.assertRaises(HTTPException) as raised:
                await create_analysis(request)

        self.assertEqual(raised.exception.status_code, 422)

    async def test_wazuh_api_returns_policy_and_correlation(self):
        event = make_event()
        request = WazuhAnalysisRequest(
            limit=10,
            since_minutes=30,
            requested_language="ja",
        )
        result = make_result(event.event_id, uuid4())
        orchestrator = SimpleNamespace(analyze=AsyncMock(return_value=result))

        with (
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch(
                "app.api.wazuh.asyncio.to_thread",
                new=AsyncMock(return_value="history-id"),
            ),
        ):
            response = await analyze_wazuh_events(request)

        self.assertTrue(response.policy_decision.allowed)
        self.assertEqual(
            response.policy_decision.reason,
            "Policy permits notification",
        )
        self.assertEqual(len(response.correlation.uncorrelated_event_ids), 1)

    async def test_wazuh_api_maps_threat_error_to_502(self):
        event = make_event()
        request = WazuhAnalysisRequest(limit=10, since_minutes=30)
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(
                side_effect=ThreatAnalysisError("invalid proposal")
            )
        )

        with (
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
        ):
            with self.assertRaises(HTTPException) as raised:
                await analyze_wazuh_events(request)

        self.assertEqual(raised.exception.status_code, 502)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== PHASE 2: STATIC CHECKS ====="
"$ROOT/venv/bin/python" -m py_compile \
  app/schemas/security_analysis_response.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  tests/test_security_analysis_api.py

echo "===== PHASE 2: API TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api -v

echo "===== PHASE 2: FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo "===== PHASE 2: ROUTER RESPONSE MODEL CHECK ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
from app.main import app

for route in app.routes:
    if getattr(route, "path", None) in {
        "/api/v1/analysis",
        "/api/v1/wazuh/analyze",
    }:
        print(
            route.path,
            route.methods,
            route.response_model.__name__,
        )
PY

echo "===== PHASE 2: FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  tests/test_analysis_history_policy.py \
  tests/test_security_analysis_api.py

echo "PHASE_2_COMPLETE"
```

Of the 4 API tests, 3 passed and 1 failed. The cause was not the API implementation but the type of the test's expected value (the actual response is `tuple[UUID, ...]`; the expected value was `list[UUID]`). We keep the schema as a tuple and fix the test's expected value.

## 4.3 Fixing the Test's Expected Value

`tests/test_security_analysis_api.py` is inside a directory managed by root, so run this as root (as `aidefense` it cannot be read and stops).

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== VERIFY EXECUTION IDENTITY ====="
id

echo "===== FIX: TUPLE EXPECTATION ====="
python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_security_analysis_api.py")
source = path.read_text()
old = """        self.assertEqual(
            response.correlation.uncorrelated_event_ids,
            [event.event_id],
        )
"""
new = """        self.assertEqual(
            response.correlation.uncorrelated_event_ids,
            (event.event_id,),
        )
"""
if old not in source:
    raise SystemExit("Expected assertion not found; no change made")
path.write_text(source.replace(old, new, 1))
print("TEST_EXPECTATION_UPDATED")
PY

echo "===== API TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api -v

echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo "===== ROUTER RESPONSE MODEL CHECK ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
from app.main import app

expected = {"/api/v1/analysis", "/api/v1/wazuh/analyze"}
found = set()

for route in app.routes:
    path = getattr(route, "path", None)
    if path in expected:
        found.add(path)
        print(path, sorted(route.methods), route.response_model.__name__)

if found != expected:
    raise SystemExit(f"Missing routes: {sorted(expected - found)}")
PY

echo "===== FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/schemas/security_analysis_response.py \
  app/services/analysis_history.py \
  app/api/analysis.py \
  app/api/wazuh.py \
  tests/test_analysis_history_policy.py \
  tests/test_security_analysis_api.py

echo "PHASE_2_RETEST_COMPLETE"
```

**All 43 tests passed.** The final route check stopped with the message that `/api/v1/analysis` and `/api/v1/wazuh/analyze` were missing, but that was a problem with the way of checking (4.4).

## 4.4 Checking the Registered Routes

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== MAIN.PY ====="
nl -ba app/main.py | sed -n '1,155p'

echo "===== ANALYSIS ROUTER ====="
nl -ba app/api/analysis.py | sed -n '1,180p'

echo "===== WAZUH ROUTER ====="
nl -ba app/api/wazuh.py | sed -n '1,200p'

echo "===== LIVE IMPORT AND ROUTER OBJECTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" - <<'PY'
import app.main as main
import app.api.analysis as analysis
import app.api.wazuh as wazuh

print("main_file:", main.__file__)
print("analysis_file:", analysis.__file__)
print("wazuh_file:", wazuh.__file__)

for name, router in (
    ("analysis_router", analysis.router),
    ("wazuh_router", wazuh.router),
):
    print(f"\n{name}:")
    for route in router.routes:
        print(
            "path=", getattr(route, "path", None),
            "methods=", sorted(getattr(route, "methods", None) or []),
            "response_model=", getattr(
                getattr(route, "response_model", None), "__name__", None
            ),
        )

print("\napp routes:")
for route in main.app.routes:
    print(
        "path=", getattr(route, "path", None),
        "methods=", sorted(getattr(route, "methods", None) or []),
    )

print("\nOpenAPI paths:")
print(sorted(main.app.openapi().get("paths", {}).keys()))
PY

echo "ROUTER_REGISTRATION_DIAGNOSTIC_COMPLETE"
```

The API routes were registered correctly. In FastAPI 0.165.0, routes registered with `include_router()` go into an internal structure, so simply listing `app.routes` does not show them (as in Part 57).

| API | Method | Response model |
|---|---|---|
| `/api/v1/analysis` | POST | `SecurityAnalysisResponse` |
| `/api/v1/wazuh/analyze` | POST | `SecurityAnalysisResponse` |
| `/api/v1/wazuh/events` | GET | unchanged |

# Chapter 5: Integration Tests over HTTP

## 5.1 Authentication and the Test Environment

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== API AUTH IMPLEMENTATION ====="
nl -ba app/core/api_auth.py | sed -n '1,260p'

echo "===== API TOKEN SERVICE ====="
nl -ba app/services/api_tokens.py | sed -n '1,260p'

echo "===== CURRENT API TESTS ====="
nl -ba tests/test_security_analysis_api.py | sed -n '1,300p'

echo "===== REQUEST AND RESPONSE SCHEMAS ====="
nl -ba app/schemas/analysis.py | sed -n '1,220p'
nl -ba app/schemas/security_event.py | sed -n '1,240p'
nl -ba app/schemas/wazuh.py | sed -n '1,180p'
nl -ba app/schemas/security_analysis_response.py | sed -n '1,220p'

echo "===== HTTP TEST CLIENT AVAILABILITY ====="
"$ROOT/venv/bin/python" - <<'PY'
from importlib.metadata import PackageNotFoundError, version

for package in ("fastapi", "starlette", "httpx", "anyio"):
    try:
        print(f"{package}={version(package)}")
    except PackageNotFoundError:
        print(f"{package}=NOT_INSTALLED")

try:
    from fastapi.testclient import TestClient
    print("FASTAPI_TESTCLIENT=AVAILABLE")
except Exception as exc:
    print(f"FASTAPI_TESTCLIENT=UNAVAILABLE:{type(exc).__name__}")
PY

echo "HTTP_INTEGRATION_TEST_DISCOVERY_COMPLETE"
```

- Authentication uses Bearer tokens; the analysis APIs need `analyze`, and fetching Wazuh events needs `read`
- Authentication failure is `401`, insufficient permission is `403`, and a failure of the authentication DB is `503`
- If `TestClient` is not used as a context manager, initialization of the production DB by the lifespan can be avoided

## 5.2 Adding and Running the Tests

Only `tests/test_security_analysis_api.py` changes.

> **Run on: VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== ADD HTTP INTEGRATION TESTS ====="
cat >> tests/test_security_analysis_api.py <<'PY'


class TestSecurityAnalysisHTTP(unittest.TestCase):
    """Exercise the registered FastAPI routes through real HTTP requests."""

    @classmethod
    def setUpClass(cls):
        from fastapi.testclient import TestClient
        from app.main import app

        # Deliberately avoid the TestClient context manager:
        # application lifespan must not initialize production databases.
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.event = make_event()
        self.request_id = uuid4()
        self.event_payload = self.event.model_dump(mode="json")

    def _analysis_payload(self):
        return {
            "request_id": str(self.request_id),
            "events": [self.event_payload],
            "analysis_context": "HTTP integration test",
            "requested_language": "ja",
        }

    def _mock_orchestrator(self):
        result = make_result(self.event.event_id, self.request_id)
        orchestrator = SimpleNamespace(
            analyze=AsyncMock(return_value=result)
        )
        return orchestrator

    def test_analysis_without_token_returns_401(self):
        response = self.client.post(
            "/api/v1/analysis",
            json=self._analysis_payload(),
        )
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_analysis_invalid_token_returns_401(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer invalid-token"},
                json=self._analysis_payload(),
            )

        self.assertEqual(response.status_code, 401)

    def test_analysis_insufficient_scope_returns_403(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer read-only-token"},
                json=self._analysis_payload(),
            )

        self.assertEqual(response.status_code, 403)

    def test_analysis_success_returns_policy_json(self):
        orchestrator = self._mock_orchestrator()

        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.analysis.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch("app.api.analysis.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/analysis",
                headers={"Authorization": "Bearer valid-analyze-token"},
                json=self._analysis_payload(),
            )

        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertIn("proposal", body)
        self.assertIn("correlation", body)
        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
        self.assertEqual(
            body["policy_decision"]["action_proposal"]["action_type"],
            "notify",
        )
        self.assertEqual(
            body["correlation"]["uncorrelated_event_ids"],
            [str(self.event.event_id)],
        )

    def test_wazuh_analysis_success_returns_policy_json(self):
        orchestrator = self._mock_orchestrator()

        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.wazuh.fetch_wazuh_events",
                new=AsyncMock(return_value=[self.event]),
            ),
            patch(
                "app.api.wazuh.SecurityAnalysisOrchestrator",
                return_value=orchestrator,
            ),
            patch("app.api.wazuh.save_analysis"),
        ):
            response = self.client.post(
                "/api/v1/wazuh/analyze",
                headers={"Authorization": "Bearer valid-analyze-token"},
                json={
                    "limit": 10,
                    "since_minutes": 30,
                    "requested_language": "ja",
                },
            )

        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertIn("proposal", body)
        self.assertIn("correlation", body)
        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
        self.assertEqual(
            body["policy_decision"]["action_proposal"]["action_type"],
            "notify",
        )


PY

echo "===== HTTP INTEGRATION TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api.TestSecurityAnalysisHTTP -v

echo "===== COMPLETE API TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_security_analysis_api -v

echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo "===== CHANGE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_security_analysis_api.py

echo "HTTP_INTEGRATION_TESTS_COMPLETE"
```

| Item checked | Result |
|---|---|
| No token | `401` |
| Invalid token | `401` |
| Insufficient permission | `403` |
| Normal response from `/api/v1/analysis` | passed |
| Normal response from `/api/v1/wazuh/analyze` | passed |
| All tests | **48 passed** |

# Closing Notes

In Part 72 we built the defense decision into the analysis orchestration and made the two analysis APIs return it.

| Item | Result |
|---|---|
| Orchestration agent | correlation → threat analysis → defense decision; the result includes `policy_decision` |
| History saving | records `pending`, `rejected` or `not_required` based on the defense decision |
| API | `/api/v1/analysis` and `/api/v1/wazuh/analyze` return `SecurityAnalysisResponse` |
| Tests | all 48 passed |
| Production | the service has not been restarted (it is still running the old code) |

In the next part, Part 73, we check with tests that rejected actions do not end up awaiting approval or executable.
