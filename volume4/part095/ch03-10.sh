# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.5 The Authentication Entry Point and the Response Model
# Run on: VM 230
# Script 10 of chapter 3 in this part

cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from uuid import uuid4

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal, RecommendedAction
from app.schemas.security_analysis_response import SecurityAnalysisResponse
from app.schemas.security_report import SecurityReport
from app.agents.defense_policy import DefensePolicyDecision
from app.agents.incident_correlation import IncidentCorrelationResult
from app.agents.security_report import SecurityReportAgent
from app.schemas.security_event import SecurityEvent

print("RESPONSE_MODEL_HAS_REPORT:",
      "report" in SecurityAnalysisResponse.model_fields)
print("REPORT_MODEL_FIELDS:", len(SecurityReport.model_fields))
print("REPORT_AGENT_IMPORT: OK")
print("CHECK_COMPLETE")
PY
