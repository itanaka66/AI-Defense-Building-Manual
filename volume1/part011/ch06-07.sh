# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 6: Data Types (Schemas)
# Section: 6.2 AI Analysis Requests (analysis.py)
# Run on: VM 230 ai-defense-manager (root)
# Script 7 of chapter 6 in this part

cat > /opt/ai-defense-manager/app/schemas/analysis.py <<'PY'
from uuid import UUID, uuid4

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.security_event import SecurityEvent


class AIAnalysisRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    request_id: UUID = Field(default_factory=uuid4)
    events: list[SecurityEvent] = Field(min_length=1, max_length=100)
    analysis_context: str | None = Field(default=None, max_length=2000)
    requested_language: str = Field(default="ja", pattern=r"^(ja|en)$")
PY
