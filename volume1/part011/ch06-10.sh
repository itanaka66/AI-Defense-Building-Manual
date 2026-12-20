# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.3 AI Analysis Results (analysis_proposal.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 10 of chapter 6 in this part

cat > /opt/ai-defense-manager/app/schemas/analysis_proposal.py <<'PY'
from enum import Enum
from ipaddress import ip_address
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, model_validator


class RecommendedAction(str, Enum):
    NO_ACTION = "no_action"
    MONITOR = "monitor"
    COLLECT_EVIDENCE = "collect_evidence"
    NOTIFY = "notify"
    HUMAN_REVIEW = "human_review"
    TEMPORARY_BLOCK_IP = "temporary_block_ip"


class AIAnalysisProposal(BaseModel):
    model_config = ConfigDict(extra="forbid")

    summary: str = Field(min_length=1, max_length=2000)
    severity: str = Field(pattern=r"^(info|low|medium|high|critical)$")
    confidence: float = Field(ge=0.0, le=1.0)

    evidence_event_ids: list[UUID] = Field(min_length=1, max_length=100)

    recommended_action: RecommendedAction

    target_ip: str | None = None
    ttl_seconds: int | None = Field(default=None, ge=1, le=900)

    requires_human_approval: bool = True
    reasoning: str = Field(min_length=1, max_length=4000)

    @model_validator(mode="after")
    def validate_action_constraints(self):
        if self.recommended_action == RecommendedAction.TEMPORARY_BLOCK_IP:
            if self.target_ip is None:
                raise ValueError("target_ip is required for block proposals")

            if self.ttl_seconds is None:
                raise ValueError("ttl_seconds is required for block proposals")

            if len(set(self.evidence_event_ids)) < 2:
                raise ValueError("block proposals require at least two distinct evidence events")

            address = ip_address(self.target_ip)

            if not address.is_global:
                raise ValueError("only globally routable IP addresses may be proposed for blocking")

            if not self.requires_human_approval:
                raise ValueError("block proposals must require human approval")

        elif self.target_ip is not None or self.ttl_seconds is not None:
            raise ValueError("target_ip and ttl_seconds are only valid for block proposals")

        return self
PY
