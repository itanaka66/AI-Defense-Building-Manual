# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.1 Security Events (security_event.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 2 of chapter 6 in this part

cat > /opt/ai-defense-manager/app/schemas/security_event.py <<'PY'
from datetime import datetime, timezone
from ipaddress import ip_address
from typing import Literal
from uuid import UUID, uuid4

from pydantic import BaseModel, ConfigDict, Field, field_validator


class SecurityEvent(BaseModel):
    model_config = ConfigDict(extra="forbid")

    event_id: UUID = Field(default_factory=uuid4)
    source: Literal["wazuh", "prometheus", "victoriametrics", "internal"]
    observed_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )

    severity: Literal["info", "low", "medium", "high", "critical"]
    rule_id: str | None = Field(default=None, max_length=64)
    rule_description: str | None = Field(default=None, max_length=512)

    source_ip: str | None = None
    destination_ip: str | None = None

    agent_id: str | None = Field(default=None, max_length=64)
    agent_name: str | None = Field(default=None, max_length=128)

    event_category: str = Field(min_length=1, max_length=64)
    event_summary: str = Field(min_length=1, max_length=512)

    @field_validator("observed_at")
    @classmethod
    def require_timezone(cls, value: datetime) -> datetime:
        if value.tzinfo is None or value.utcoffset() is None:
            raise ValueError("observed_at must include a timezone")
        return value

    @field_validator("source_ip", "destination_ip")
    @classmethod
    def validate_ip_address(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return str(ip_address(value))
PY
