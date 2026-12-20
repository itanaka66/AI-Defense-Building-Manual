# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 12 — Chapter 4: The Analysis API
# Section: 4.1 Creating the API
# Run on: VM 230 ai-defense-manager (root)
# Script 3 of chapter 4 in this part

cat > /opt/ai-defense-manager/app/api/analysis.py <<'PY'
from fastapi import APIRouter, HTTPException

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.services.ai_analysis import AIAnalysisError, analyze_events

router = APIRouter(prefix="/api/v1", tags=["AI Analysis"])


@router.post(
    "/analysis",
    response_model=AIAnalysisProposal,
)
async def create_analysis(
    request: AIAnalysisRequest,
) -> AIAnalysisProposal:
    try:
        return await analyze_events(request)
    except AIAnalysisError as exc:
        raise HTTPException(
            status_code=502,
            detail="AI analysis failed or returned an invalid response",
        ) from exc
PY
