cat > /opt/ai-defense-manager/app/schemas/wazuh.py <<'PY'
from pydantic import BaseModel, ConfigDict, Field


class WazuhAnalysisRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    limit: int = Field(default=50, ge=1, le=100)
    since_minutes: int = Field(default=60, ge=1, le=1440)
    analysis_context: str | None = Field(default=None, max_length=2000)
    requested_language: str = Field(default="ja", pattern=r"^(ja|en)$")
PY
