# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.1 File Permissions and Import
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager

runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import sys

sys.path.insert(0, "/opt/ai-defense-manager")

from app.agents.security_report import SecurityReportAgent
from app.agents.security_analysis_orchestrator import (
    SecurityAnalysisOrchestrator,
)
from app.schemas.security_report import SecurityReport
from app.schemas.security_analysis_response import (
    SecurityAnalysisResponse,
)

print("SECURITY_REPORT_AGENT_IMPORT: OK")
print("ORCHESTRATOR_IMPORT: OK")
print("SECURITY_REPORT_SCHEMA_IMPORT: OK")
print("API_RESPONSE_SCHEMA_IMPORT: OK")

orchestrator = SecurityAnalysisOrchestrator()
print("ORCHESTRATOR_CONSTRUCTION: OK")
print("REPORT_AGENT_TYPE:", type(orchestrator._report_agent).__name__)
print("REPORT_SCHEMA_FIELDS:", len(SecurityReport.model_fields))
print("RESPONSE_HAS_REPORT_FIELD:", "report" in SecurityAnalysisResponse.model_fields)
PY
