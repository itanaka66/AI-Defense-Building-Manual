---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 94: The Fifth Agent: SecurityReportAgent"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 94 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 93 we built daily DB backups. Here we build the last remaining of the five agents in the original plan: the fifth, "an agent that creates security reports" (SecurityReportAgent).

| Agent | State |
|---|---|
| LogAnalysisAgent (log analysis) | built |
| ThreatAnalysisAgent (threat analysis) | built |
| IncidentCorrelationAgent (incident correlation analysis) | built |
| DefensePolicyAgent (deciding on defense proposals) | built |
| SecurityReportAgent (security reports) | built in this part |

SecurityReportAgent is **an agent that assembles reports by fixed steps, without calling an LLM anew**. This is to prevent severity or policy decisions from changing through the AI reinterpreting them, and to include in the report only the finalized results of the other four agents.

- Combine the results of the four agents (severity, confidence, evidence events, correlated incidents)
- State the result of the defense policy decision, showing the analysis result and the server-side decision separately
- State what has not been confirmed and the constraints of the analysis
- Use a machine-readable JSON form, supporting both Japanese and English
- Process IP addresses, email addresses, credentials and the like with the existing sanitizer
- Never take defensive actions or change approval states

In this part, the running service (`ai-defense-manager.service`) is not restarted and no DB tables are added.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Checking the Current Design

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== PROJECT STRUCTURE ====="
find app tests -maxdepth 3 -type f \
  \( -name '*.py' -o -name '*.sql' \) 2>/dev/null | sort

echo
echo "===== AGENT RELATED FILES ====="
find app -type f -name '*.py' \
  | grep -Ei 'agent|analysis|report|incident|threat|policy' \
  | sort

echo
echo "===== EXISTING AGENT CLASSES ====="
grep -RInE 'class .*Agent|class .*Report|SecurityReport|report_generator' \
  app tests --include='*.py' 2>/dev/null | head -100

echo
echo "===== API ROUTES ====="
grep -RInE '@router\\.(get|post|put)|@app\\.(get|post|put)' \
  app/api app --include='*.py' 2>/dev/null | head -100

echo
echo "===== REPORT RELATED TESTS ====="
find tests -type f -name 'test_*.py' 2>/dev/null \
  | grep -Ei 'agent|report|analysis|incident|threat' \
  | sort

echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-manager.service
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== SECURITY ANALYSIS ORCHESTRATOR ====="
sed -n '1,280p' app/agents/security_analysis_orchestrator.py

echo
echo "===== ANALYSIS SCHEMAS ====="
sed -n '1,260p' app/schemas/security_analysis_response.py
sed -n '1,240p' app/schemas/analysis.py

echo
echo "===== ANALYSIS PROPOSAL SCHEMA ====="
sed -n '1,240p' app/schemas/analysis_proposal.py

echo
echo "===== ANALYSIS API ====="
sed -n '1,300p' app/api/analysis.py

echo
echo "===== ANALYSIS HISTORY SERVICE ====="
sed -n '1,280p' app/services/analysis_history.py

echo
echo "===== EXISTING AGENT INTERFACES ====="
for f in app/agents/log_analysis.py app/agents/threat_analysis.py \
         app/agents/incident_correlation.py app/agents/defense_policy.py; do
  echo "--- $f"
  sed -n '1,220p' "$f"
done

echo
echo "===== MAIN ROUTER REGISTRATION ====="
sed -n '1,260p' app/main.py
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== ORCHESTRATOR ====="
sed -n '1,300p' app/agents/security_analysis_orchestrator.py

echo
echo "===== SECURITY RESPONSE SCHEMA ====="
sed -n '1,300p' app/schemas/security_analysis_response.py

echo
echo "===== ANALYSIS REQUEST SCHEMA ====="
sed -n '1,260p' app/schemas/analysis.py

echo
echo "===== PROPOSAL SCHEMA ====="
sed -n '1,260p' app/schemas/analysis_proposal.py

echo
echo "===== EVENT SANITIZER ====="
sed -n '1,240p' app/services/event_sanitizer.py

echo
echo "===== ORCHESTRATOR TESTS ====="
sed -n '1,300p' tests/test_security_analysis_orchestrator.py

echo
echo "===== RESPONSE/API TESTS ====="
sed -n '1,260p' tests/test_security_analysis_api.py
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WAZUH API RESPONSE CONTRACT ====="
sed -n '1,300p' app/api/wazuh.py

echo
echo "===== WAZUH SCHEMAS ====="
sed -n '1,260p' app/schemas/wazuh.py

echo
echo "===== SECURITY EVENT SCHEMA ====="
sed -n '1,260p' app/schemas/security_event.py

echo
echo "===== RESPONSE MODEL REFERENCES ====="
grep -RIn "SecurityAnalysisResponse\\|SecurityAnalysisResult" \
  app tests --include='*.py' 2>/dev/null

echo
echo "===== GIT WORKTREE ====="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git status --short
else
  echo "GIT_WORKTREE_NOT_AVAILABLE"
fi
```

The Wazuh analysis API also uses the same `SecurityAnalysisResponse` as `/api/v1/analysis` and goes through the same orchestrator. Adding the report to the orchestrator's result and the shared response reflects it in both APIs. It is not connected to the approval API or the execution gateway.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== WAZUH EDGE TESTS ====="
sed -n '1,320p' tests/test_wazuh_api_edges.py

echo
echo "===== RESPONSE CONSTRUCTION TESTS ====="
grep -RIn "from_result\\|SecurityAnalysisResult(" tests --include='*.py'

echo
echo "===== SANITIZER TESTS ====="
grep -RIn "sanitize_analysis_text" tests --include='*.py'

echo
echo "===== TEST CONFIGURATION ====="
ls -l pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null
```

The existing tests create `SecurityAnalysisResult` directly, so making the report field required would break compatibility. We allow the report to be omitted in existing tests and external stand-ins, and design it so that the real orchestrator always has SecurityReportAgent create the report.

# Chapter 2: Building It

## 2.1 The Agent and Integration

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

cat > app/schemas/security_report.py <<'PY'
"""Structured security report generated from validated analysis results."""

from datetime import datetime, timezone
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


class SecurityReport(BaseModel):
    """Machine-readable report; it never authorizes or executes an action."""

    model_config = ConfigDict(extra="forbid", frozen=True)

    report_version: str = "1.0"
    generated_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )
    requested_language: str = Field(pattern=r"^(ja|en)$")
    summary: str = Field(min_length=1, max_length=2000)
    reasoning: str = Field(min_length=1, max_length=4000)
    severity: str = Field(pattern=r"^(info|low|medium|high|critical)$")
    confidence: float = Field(ge=0.0, le=1.0)
    recommended_action: str
    event_count: int = Field(ge=1)
    evidence_event_ids: tuple[UUID, ...]
    correlated_event_ids: tuple[UUID, ...]
    uncorrelated_event_ids: tuple[UUID, ...]
    incident_count: int = Field(ge=0)
    policy_allowed: bool
    policy_reason: str = Field(min_length=1, max_length=1000)
    policy_action_type: str | None = None
    requires_human_approval: bool
    limitations: tuple[str, ...]
PY

cat > app/agents/security_report.py <<'PY'
"""Deterministic security report assembly from validated agent outputs."""

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_report import SecurityReport
from app.services.event_sanitizer import sanitize_analysis_text


class SecurityReportError(ValueError):
    """Raised when report inputs are internally inconsistent."""


class SecurityReportAgent:
    """Build a sanitized report without invoking an LLM or taking action."""

    @staticmethod
    def _clean(value: str, limit: int) -> str:
        return sanitize_analysis_text(value, limit)

    def generate(
        self,
        request: AIAnalysisRequest,
        proposal: AIAnalysisProposal,
        correlation: IncidentCorrelationResult,
        policy_decision: DefensePolicyDecision,
    ) -> SecurityReport:
        event_ids = {event.event_id for event in request.events}
        evidence_ids = tuple(proposal.evidence_event_ids)
        correlated_ids = tuple(
            event_id
            for cluster in correlation.clusters
            for event_id in cluster.event_ids
        )
        uncorrelated_ids = tuple(correlation.uncorrelated_event_ids)

        if len(event_ids) != len(request.events):
            raise SecurityReportError("request contains duplicate event IDs")
        if len(set(evidence_ids)) != len(evidence_ids):
            raise SecurityReportError("duplicate evidence event IDs")
        if not set(evidence_ids).issubset(event_ids):
            raise SecurityReportError("evidence references unknown events")
        if len(set(correlated_ids)) != len(correlated_ids):
            raise SecurityReportError("correlation contains duplicate event IDs")
        if not set(correlated_ids).issubset(event_ids):
            raise SecurityReportError("correlation references unknown events")
        if len(set(uncorrelated_ids)) != len(uncorrelated_ids):
            raise SecurityReportError("uncorrelated list contains duplicate IDs")
        if not set(uncorrelated_ids).issubset(event_ids):
            raise SecurityReportError("uncorrelated list references unknown events")
        if set(correlated_ids).intersection(uncorrelated_ids):
            raise SecurityReportError("correlated and uncorrelated events overlap")
        if set(correlated_ids).union(uncorrelated_ids) != event_ids:
            raise SecurityReportError("correlation does not account for every event")

        action = policy_decision.action_proposal
        if policy_decision.allowed:
            if (
                proposal.recommended_action != RecommendedAction.NO_ACTION
                and action is None
            ):
                raise SecurityReportError(
                    "allowed action is missing its server policy proposal"
                )
        elif action is not None:
            raise SecurityReportError(
                "rejected policy decision contains an action proposal"
            )

        limitations: list[str] = []
        if uncorrelated_ids:
            limitations.append(
                "相関できていないイベントがあります"
                if request.requested_language == "ja"
                else "Some events could not be correlated."
            )
        if proposal.confidence < 0.70:
            limitations.append(
                "分析信頼度が低いため、追加確認が必要です"
                if request.requested_language == "ja"
                else "Low analysis confidence requires additional review."
            )
        if not policy_decision.allowed:
            limitations.append(
                "サーバーポリシーにより提案された処置は許可されていません"
                if request.requested_language == "ja"
                else "The proposed action was rejected by server policy."
            )

        return SecurityReport(
            requested_language=request.requested_language,
            summary=self._clean(proposal.summary, 2000),
            reasoning=self._clean(proposal.reasoning, 4000),
            severity=proposal.severity,
            confidence=proposal.confidence,
            recommended_action=proposal.recommended_action.value,
            event_count=len(request.events),
            evidence_event_ids=evidence_ids,
            correlated_event_ids=correlated_ids,
            uncorrelated_event_ids=uncorrelated_ids,
            incident_count=len(correlation.clusters),
            policy_allowed=policy_decision.allowed,
            policy_reason=self._clean(policy_decision.reason, 1000),
            policy_action_type=action.action_type.value if action else None,
            requires_human_approval=(
                action.requires_human_approval if action else False
            ),
            limitations=tuple(limitations),
        )
PY

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/agents/security_analysis_orchestrator.py")
source = path.read_text()

source = source.replace(
    "from app.agents.threat_analysis import ThreatAnalysisAgent\n",
    "from app.agents.threat_analysis import ThreatAnalysisAgent\n"
    "from app.agents.security_report import SecurityReportAgent\n",
)
source = source.replace(
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n",
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n"
    "from app.schemas.security_report import SecurityReport\n",
)
source = source.replace(
    "    policy_decision: DefensePolicyDecision\n",
    "    policy_decision: DefensePolicyDecision\n"
    "    report: SecurityReport | None = None\n",
)
source = source.replace(
    "        defense_policy_agent: DefensePolicyAgent | None = None,\n",
    "        defense_policy_agent: DefensePolicyAgent | None = None,\n"
    "        report_agent: SecurityReportAgent | None = None,\n",
)
source = source.replace(
    "        self._defense_policy_agent = (\n"
    "            defense_policy_agent or DefensePolicyAgent()\n"
    "        )\n",
    "        self._defense_policy_agent = (\n"
    "            defense_policy_agent or DefensePolicyAgent()\n"
    "        )\n"
    "        self._report_agent = report_agent or SecurityReportAgent()\n",
)
source = source.replace(
    "        return SecurityAnalysisResult(\n"
    "            proposal=proposal,\n"
    "            correlation=correlation,\n"
    "            policy_decision=policy_decision,\n"
    "        )\n",
    "        report = self._report_agent.generate(\n"
    "            request, proposal, correlation, policy_decision\n"
    "        )\n\n"
    "        return SecurityAnalysisResult(\n"
    "            proposal=proposal,\n"
    "            correlation=correlation,\n"
    "            policy_decision=policy_decision,\n"
    "            report=report,\n"
    "        )\n",
)
if "self._report_agent.generate(" not in source:
    raise SystemExit("ERROR: orchestrator integration pattern not found")
path.write_text(source)

path = Path("app/schemas/security_analysis_response.py")
source = path.read_text()
source = source.replace(
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n",
    "from app.schemas.analysis_proposal import AIAnalysisProposal\n"
    "from app.schemas.security_report import SecurityReport\n",
)
source = source.replace(
    "    policy_decision: DefensePolicyDecisionResponse\n",
    "    policy_decision: DefensePolicyDecisionResponse\n"
    "    report: SecurityReport | None = None\n",
)
source = source.replace(
    "            policy_decision=policy_decision,\n",
    "            policy_decision=policy_decision,\n"
    "            report=getattr(result, 'report', None),\n",
)
if "report=getattr(result" not in source:
    raise SystemExit("ERROR: response integration pattern not found")
path.write_text(source)

print("IMPLEMENTATION_FILES_CREATED")
print("ORCHESTRATOR_AND_RESPONSE_UPDATED")
PY

echo "===== FILES ====="
ls -l app/agents/security_report.py app/schemas/security_report.py

echo
echo "===== INTEGRATION ====="
grep -n "SecurityReport\\|report=" \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py
```

We created the report schema (`app/schemas/security_report.py`) and the agent itself (`app/agents/security_report.py`), and built them into the orchestrator and the shared response.

## 2.2 Existing Tests

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_analysis_orchestrator \
  tests.test_security_analysis_api \
  tests.test_wazuh_api_edges
```

The 25 related existing tests passed. Authentication of the analysis API and the Wazuh API, error handling for history saving, and compatibility with the policy decision are maintained.

## 2.3 Dedicated Tests

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

cat > tests/test_security_report_agent.py <<'PY'
import unittest
from datetime import datetime, timezone
from uuid import uuid4

from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import (
    IncidentCluster,
    IncidentCorrelationResult,
)
from app.agents.security_report import (
    SecurityReportAgent,
    SecurityReportError,
)
from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import (
    AIAnalysisProposal,
    RecommendedAction,
)
from app.schemas.security_event import SecurityEvent


class TestSecurityReportAgent(unittest.TestCase):
    def setUp(self):
        self.event_id = uuid4()
        self.event = SecurityEvent(
            event_id=self.event_id,
            source="internal",
            observed_at=datetime.now(timezone.utc),
            severity="high",
            event_category="authentication",
            event_summary="Synthetic security report test",
        )
        self.request = AIAnalysisRequest(
            events=[self.event],
            requested_language="ja",
        )
        self.proposal = AIAnalysisProposal(
            summary="Test analysis",
            severity="high",
            confidence=0.95,
            evidence_event_ids=[self.event_id],
            recommended_action=RecommendedAction.NO_ACTION,
            reasoning="Test reasoning",
        )
        self.correlation = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(self.event_id,),
        )
        self.policy = DefensePolicyDecision(
            allowed=True,
            reason="No action required",
            action_proposal=None,
        )
        self.agent = SecurityReportAgent()

    def generate(self):
        return self.agent.generate(
            self.request,
            self.proposal,
            self.correlation,
            self.policy,
        )

    def test_generates_japanese_report(self):
        report = self.generate()

        self.assertEqual(report.requested_language, "ja")
        self.assertEqual(report.severity, "high")
        self.assertEqual(report.event_count, 1)
        self.assertEqual(report.evidence_event_ids, (self.event_id,))
        self.assertEqual(report.uncorrelated_event_ids, (self.event_id,))
        self.assertEqual(report.incident_count, 0)
        self.assertTrue(report.policy_allowed)
        self.assertIsNone(report.policy_action_type)
        self.assertFalse(report.requires_human_approval)
        self.assertTrue(report.limitations)

    def test_generates_english_report(self):
        request = self.request.model_copy(
            update={"requested_language": "en"}
        )
        report = self.agent.generate(
            request, self.proposal, self.correlation, self.policy
        )

        self.assertEqual(report.requested_language, "en")
        self.assertIn("could not be correlated", report.limitations[0])

    def test_sanitizes_sensitive_text(self):
        proposal = self.proposal.model_copy(
            update={
                "summary": "Contact admin@example.com from 8.8.8.8",
                "reasoning": "Bearer abcdefghijklmnopqrstuvwxyz012345",
            }
        )
        report = self.agent.generate(
            self.request, proposal, self.correlation, self.policy
        )

        self.assertNotIn("admin@example.com", report.summary)
        self.assertNotIn("8.8.8.8", report.summary)
        self.assertNotIn("abcdefghijklmnopqrstuvwxyz012345", report.reasoning)
        self.assertIn("[REDACTED_EMAIL]", report.summary)
        self.assertIn("[REDACTED_IP]", report.summary)
        self.assertIn("[REDACTED_SECRET]", report.reasoning)

    def test_rejects_incomplete_correlation_coverage(self):
        correlation = IncidentCorrelationResult(
            clusters=(),
            uncorrelated_event_ids=(),
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, self.proposal, correlation, self.policy
            )

    def test_rejects_unknown_evidence_event(self):
        proposal = self.proposal.model_copy(
            update={"evidence_event_ids": [uuid4()]}
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, proposal, self.correlation, self.policy
            )

    def test_rejects_overlap_between_correlated_and_uncorrelated(self):
        cluster = IncidentCluster(
            agent_id="agent-1",
            event_category="authentication",
            event_ids=(self.event_id,),
            started_at=self.event.observed_at,
            ended_at=self.event.observed_at,
        )
        correlation = IncidentCorrelationResult(
            clusters=(cluster,),
            uncorrelated_event_ids=(self.event_id,),
        )

        with self.assertRaises(SecurityReportError):
            self.agent.generate(
                self.request, self.proposal, correlation, self.policy
            )

    def test_policy_rejection_is_reported_without_action(self):
        rejected = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected the proposal",
            action_proposal=None,
        )
        report = self.agent.generate(
            self.request, self.proposal, self.correlation, rejected
        )

        self.assertFalse(report.policy_allowed)
        self.assertIsNone(report.policy_action_type)
        self.assertFalse(report.requires_human_approval)
        self.assertTrue(report.limitations)

    def test_report_is_immutable(self):
        report = self.generate()

        with self.assertRaises(Exception):
            report.severity = "critical"


if __name__ == "__main__":
    unittest.main()
PY

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_report_agent
```

The 8 dedicated tests passed (Japanese and English reports, masking of secrets, verification of consistency of the correlation data, a safe report when the policy rejects, and the report not changing).

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
```

All 266 passed.

## 2.4 Checking Git

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== GIT STATUS ====="
git status --short

echo
echo "===== DIFF CHECK ====="
git diff --check

echo
echo "===== DIFF STAT ====="
git diff --stat

echo
echo "===== NEW FILES ====="
ls -l \
  app/agents/security_report.py \
  app/schemas/security_report.py \
  tests/test_security_report_agent.py
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== PROJECT DIRECTORY ====="
pwd
ls -ld . .. /opt

echo
echo "===== GIT METADATA ====="
for d in \
  /opt/ai-defense-manager/.git \
  /opt/.git \
  /.git \
  /root/ai-defense-manager/.git
do
  if [ -e "$d" ]; then
    ls -ld "$d"
  else
    echo "NOT_FOUND: $d"
  fi
done

echo
echo "===== PROJECT TOP LEVEL ====="
ls -la | head -40

echo
echo "===== GIT CONFIG ====="
git config --global --get-regexp '^(safe|init|user)\.' 2>/dev/null || true
```

`/opt/ai-defense-manager` was not a Git repository, and there was no `.git` in the parent directories either. This directory is placed as a copy for running the application. Running `git init` here would create a separate Git history unrelated to the original repository, so we do not do it.

# Chapter 3: Confirming That the Report Is in the HTTP Response

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== API ROUTES ====="
grep -R -n -E 'SecurityAnalysisResponse|from_result|security_analysis|wazuh.*analy' \
  app/api app/routers app 2>/dev/null | head -100

echo
echo "===== RESPONSE SCHEMA ====="
sed -n '1,180p' app/schemas/security_analysis_response.py

echo
echo "===== ORCHESTRATOR ====="
sed -n '1,150p' app/agents/security_analysis_orchestrator.py

echo
echo "===== API TEST RESPONSE ASSERTIONS ====="
grep -n -A18 -B8 -E 'success_returns|policy_json|correlation' \
  tests/test_security_analysis_api.py tests/test_wazuh_api_edges.py | head -180
```

`report` has been added to the API response schema, but the current API tests' stand-in results contain no report. The existing tests passing alone cannot show that the actual report JSON comes out in the HTTP response.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== HTTP TEST FIXTURES ====="
sed -n '175,310p' tests/test_security_analysis_api.py

echo
echo "===== SECURITY REPORT SCHEMA ====="
sed -n '1,180p' app/schemas/security_report.py

echo
echo "===== HTTP TEST IMPORTS ====="
sed -n '1,35p' tests/test_security_analysis_api.py
```

We build the report into the tests' shared result `make_result()`, and check both the normal analysis API and the Wazuh API through FastAPI's actual JSON conversion.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_security_analysis_api.py")
source = path.read_text()

old_import = (
    "from app.schemas.security_event import SecurityEvent\n"
)
new_import = (
    "from app.schemas.security_event import SecurityEvent\n"
    "from app.schemas.security_report import SecurityReport\n"
)

if new_import not in source:
    if old_import not in source:
        raise SystemExit("IMPORT_ANCHOR_NOT_FOUND")
    source = source.replace(old_import, new_import, 1)

old_return = """        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
    )
"""

new_return = """        policy_decision=SimpleNamespace(
            allowed=True,
            reason="Policy permits notification",
            action_proposal=action,
        ),
        report=SecurityReport(
            requested_language="ja",
            summary="HTTP integration security report",
            reasoning="Synthetic test evidence",
            severity="high",
            confidence=0.95,
            recommended_action="notify",
            event_count=1,
            evidence_event_ids=(event_id,),
            correlated_event_ids=(),
            uncorrelated_event_ids=(event_id,),
            incident_count=0,
            policy_allowed=True,
            policy_reason="Policy permits notification",
            policy_action_type="notify",
            requires_human_approval=True,
            limitations=("Synthetic test report",),
        ),
    )
"""

if new_return not in source:
    if old_return not in source:
        raise SystemExit("RESULT_ANCHOR_NOT_FOUND")
    source = source.replace(old_return, new_return, 1)

old_analysis_assert = """        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
"""
new_analysis_assert = """        self.assertIn("policy_decision", body)
        self.assertIn("report", body)
        self.assertEqual(
            body["report"]["summary"],
            "HTTP integration security report",
        )
        self.assertEqual(body["report"]["requested_language"], "ja")
        self.assertEqual(body["report"]["event_count"], 1)
        self.assertTrue(body["report"]["policy_allowed"])
        self.assertTrue(body["policy_decision"]["allowed"])
"""

if old_analysis_assert not in source:
    raise SystemExit("ANALYSIS_ASSERT_ANCHOR_NOT_FOUND")
source = source.replace(old_analysis_assert, new_analysis_assert, 1)

old_wazuh_assert = """        self.assertIn("policy_decision", body)
        self.assertTrue(body["policy_decision"]["allowed"])
"""
new_wazuh_assert = """        self.assertIn("policy_decision", body)
        self.assertIn("report", body)
        self.assertEqual(
            body["report"]["summary"],
            "HTTP integration security report",
        )
        self.assertEqual(body["report"]["requested_language"], "ja")
        self.assertEqual(body["report"]["event_count"], 1)
        self.assertTrue(body["report"]["policy_allowed"])
        self.assertTrue(body["policy_decision"]["allowed"])
"""

if old_wazuh_assert not in source:
    raise SystemExit("WAZUH_ASSERT_ANCHOR_NOT_FOUND")
source = source.replace(old_wazuh_assert, new_wazuh_assert, 1)

path.write_text(source)
print("HTTP_REPORT_ASSERTIONS_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m unittest -v \
  tests.test_security_analysis_api
```

The 9 tests in `tests.test_security_analysis_api` (including the added HTTP tests) passed, confirming that the report JSON comes out in both APIs.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager

/opt/ai-defense-manager/venv/bin/python -m unittest discover -s tests -v
```

All 266 passed.

# Closing Notes

In Part 94 we built the fifth agent, SecurityReportAgent, and the five agents of the original plan are now all present in the code.

| Item | Result |
|---|---|
| SecurityReportAgent | reports by fixed steps without calling an LLM (Japanese and English) |
| Integration | the orchestrator and the shared response (the analysis API and the Wazuh API) |
| Tests | 8 dedicated, 9 HTTP, all 266 passed |
| Running service | not restarted yet (the new code is not in the production process) |
| Git | `/opt/ai-defense-manager` is outside Git management |

In the next part, Part 95, we examine whether the running API uses the new code, and proceed with checks before putting it into production.
