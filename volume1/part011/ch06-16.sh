# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.4 Action Candidates (action.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 16 of chapter 6 in this part

cat > /opt/ai-defense-manager/app/schemas/action.py <<'PY'
from enum import Enum
from ipaddress import ip_address
from uuid import UUID, uuid4

from pydantic import BaseModel, ConfigDict, Field, model_validator


class ActionType(str, Enum):
    NOTIFY = "notify"
    COLLECT_EVIDENCE = "collect_evidence"
    TEMPORARY_BLOCK_IP = "temporary_block_ip"


class ApprovalStatus(str, Enum):
    PENDING = "pending"
    APPROVED = "approved"
    REJECTED = "rejected"


class ActionProposal(BaseModel):
    model_config = ConfigDict(extra="forbid")

    action_id: UUID = Field(default_factory=uuid4)
    source_analysis_id: UUID

    action_type: ActionType
    target_ip: str | None = None
    ttl_seconds: int | None = Field(default=None, ge=1, le=900)

    evidence_event_ids: list[UUID] = Field(min_length=1, max_length=100)

    approval_status: ApprovalStatus = ApprovalStatus.PENDING
    requires_human_approval: bool = True

    @model_validator(mode="after")
    def validate_action(self):
        if self.action_type == ActionType.TEMPORARY_BLOCK_IP:
            if self.target_ip is None:
                raise ValueError("target_ip is required")

            if self.ttl_seconds is None:
                raise ValueError("ttl_seconds is required")

            if len(set(self.evidence_event_ids)) < 2:
                raise ValueError("at least two distinct evidence events are required")

            if not ip_address(self.target_ip).is_global:
                raise ValueError("only globally routable IP addresses are allowed")

            if not self.requires_human_approval:
                raise ValueError("human approval is mandatory")

            if self.approval_status != ApprovalStatus.PENDING:
                raise ValueError("block proposals must start as pending")

        elif self.target_ip is not None or self.ttl_seconds is not None:
            raise ValueError("target_ip and ttl_seconds are only valid for block actions")

        return self
PY
