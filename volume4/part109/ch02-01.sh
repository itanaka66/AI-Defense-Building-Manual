# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 109 — Chapter 2: The Analysis APIs
# Section: 2.1 Switching the Authentication
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/api/analysis.py and app/api/wazuh.py
# Purpose: get the authenticated principal in the analysis APIs and pass it to analysis_runs
# Changes: 2 shadow source files only. Production source, DB and services are not changed

cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

analysis_path = Path("app/api/analysis.py")
analysis = analysis_path.read_text()
analysis = analysis.replace(
    "from app.core.api_auth import require_scope",
    "from app.core.api_auth import require_identity",
)
analysis = analysis.replace(
    '''    response_model=SecurityAnalysisResponse,
    dependencies=[Depends(require_scope("analyze"))],
)
async def create_analysis(
    request: AIAnalysisRequest,
) -> SecurityAnalysisResponse:''',
    '''    response_model=SecurityAnalysisResponse,
)
async def create_analysis(
    request: AIAnalysisRequest,
    identity: dict[str, str] = Depends(require_identity("analyze")),
) -> SecurityAnalysisResponse:''',
)
analysis = analysis.replace(
    '''            result.proposal,
            result.policy_decision,
        )''',
    '''            result.proposal,
            result.policy_decision,
            actor_principal_id=identity["principal_id"],
        )''',
)
analysis_path.write_text(analysis)

wazuh_path = Path("app/api/wazuh.py")
wazuh = wazuh_path.read_text()
wazuh = wazuh.replace(
    "from app.core.api_auth import require_scope",
    "from app.core.api_auth import require_identity, require_scope",
)
wazuh = wazuh.replace(
    '''    response_model=SecurityAnalysisResponse,
    dependencies=[Depends(require_scope("analyze"))],
)
async def analyze_wazuh_events(
    request: WazuhAnalysisRequest,
) -> SecurityAnalysisResponse:''',
    '''    response_model=SecurityAnalysisResponse,
)
async def analyze_wazuh_events(
    request: WazuhAnalysisRequest,
    identity: dict[str, str] = Depends(require_identity("analyze")),
) -> SecurityAnalysisResponse:''',
)
wazuh = wazuh.replace(
    '''            result.proposal,
            result.policy_decision,
        )''',
    '''            result.proposal,
            result.policy_decision,
            actor_principal_id=identity["principal_id"],
        )''',
)
wazuh_path.write_text(wazuh)

print("ANALYSIS_API_IDENTITY_UPDATED")
print("WAZUH_ANALYZE_IDENTITY_UPDATED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/analysis.py app/api/wazuh.py
