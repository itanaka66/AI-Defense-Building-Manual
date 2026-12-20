# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 94 — Chapter 2: Building It
# Section: 2.1 The Agent and Integration
# Run on: VM 230
# Script 1 of chapter 2 in this part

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
                "Some events could not be correlated"
                if request.requested_language == "ja"
                else "Some events could not be correlated."
            )
        if proposal.confidence < 0.70:
            limitations.append(
                "Analysis confidence is low; additional review is needed"
                if request.requested_language == "ja"
                else "Low analysis confidence requires additional review."
            )
        if not policy_decision.allowed:
            limitations.append(
                "The proposed action is not permitted by server policy"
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
