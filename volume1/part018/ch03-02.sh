# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 18 — Chapter 3: Building It into the API
# Section: 3.1 Saving request_id Too
# Run on: ai-defense-manager VM 230 (root)
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/analysis_history.py")
s = p.read_text(encoding="utf-8")
s = s.replace(
    "    run_id TEXT PRIMARY KEY,\n    created_at TEXT NOT NULL,",
    "    run_id TEXT PRIMARY KEY,\n    request_id TEXT NOT NULL,\n    created_at TEXT NOT NULL,",
)
s = s.replace(
    "                run_id, created_at, severity, confidence, summary,\n                recommended_action, reasoning, evidence_count, status\n            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'completed')",
    "                run_id, request_id, created_at, severity, confidence, summary,\n                recommended_action, reasoning, evidence_count, status\n            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'completed')",
)
s = s.replace(
    "                run_id,\n                now,\n                proposal.severity,",
    "                run_id,\n                str(request.request_id),\n                now,\n                proposal.severity,",
)
p.write_text(s, encoding="utf-8")

Path("app/api/analysis.py").write_text('''import asyncio
import sqlite3

from fastapi import APIRouter, HTTPException

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.services.ai_analysis import AIAnalysisError, analyze_events
from app.services.analysis_history import save_analysis

router = APIRouter(prefix="/api/v1", tags=["AI Analysis"])


@router.post(
    "/analysis",
    response_model=AIAnalysisProposal,
)
async def create_analysis(
    request: AIAnalysisRequest,
) -> AIAnalysisProposal:
    try:
        proposal = await analyze_events(request)
    except AIAnalysisError as exc:
        raise HTTPException(
            status_code=502,
            detail="AI analysis failed or returned an invalid response",
        ) from exc

    try:
        await asyncio.to_thread(save_analysis, request, proposal)
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Analysis succeeded but history could not be saved",
        ) from exc

    return proposal
''', encoding="utf-8")

Path("app/api/wazuh.py").write_text('''import asyncio
import sqlite3

from fastapi import APIRouter, HTTPException, Query

from app.schemas.analysis import AIAnalysisRequest
from app.schemas.analysis_proposal import AIAnalysisProposal
from app.schemas.security_event import SecurityEvent
from app.schemas.wazuh import WazuhAnalysisRequest
from app.services.ai_analysis import AIAnalysisError, analyze_events
from app.services.analysis_history import save_analysis
from app.services.wazuh_relay import WazuhRelayError, fetch_wazuh_events

router = APIRouter(prefix="/api/v1/wazuh", tags=["Wazuh"])


@router.get("/events", response_model=list[SecurityEvent])
async def get_wazuh_events(
    limit: int = Query(default=50, ge=1, le=100),
    since_minutes: int = Query(default=60, ge=1, le=1440),
) -> list[SecurityEvent]:
    try:
        return await fetch_wazuh_events(
            limit=limit,
            since_minutes=since_minutes,
        )
    except WazuhRelayError as exc:
        raise HTTPException(
            status_code=502,
            detail="Wazuh alert retrieval or validation failed",
        ) from exc


@router.post("/analyze", response_model=AIAnalysisProposal)
async def analyze_wazuh_events(
    request: WazuhAnalysisRequest,
) -> AIAnalysisProposal:
    try:
        events = await fetch_wazuh_events(
            limit=request.limit,
            since_minutes=request.since_minutes,
        )

        if not events:
            raise HTTPException(
                status_code=404,
                detail="No Wazuh alerts found in the requested time range",
            )

        analysis_request = AIAnalysisRequest(
            events=events,
            analysis_context=request.analysis_context,
            requested_language=request.requested_language,
        )

        proposal = await analyze_events(analysis_request)

    except WazuhRelayError as exc:
        raise HTTPException(
            status_code=502,
            detail="Wazuh alert retrieval or validation failed",
        ) from exc
    except AIAnalysisError as exc:
        raise HTTPException(
            status_code=502,
            detail="AI analysis failed or returned an invalid response",
        ) from exc

    try:
        await asyncio.to_thread(
            save_analysis,
            analysis_request,
            proposal,
        )
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Analysis succeeded but history could not be saved",
        ) from exc

    return proposal
''', encoding="utf-8")

Path("app/main.py").write_text('''from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.core.config import settings
from app.api.analysis import router as analysis_router
from app.api.wazuh import router as wazuh_router
from app.services.analysis_history import initialize_database


@asynccontextmanager
async def lifespan(app: FastAPI):
    initialize_database()
    yield


app = FastAPI(
    title=settings.app_name,
    description="Autonomous AI Cyber Defense Management API",
    version=settings.app_version,
    lifespan=lifespan,
)

app.include_router(analysis_router)
app.include_router(wazuh_router)


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": "ai-defense-manager",
        "version": settings.app_version,
    }
''', encoding="utf-8")

print("API_HISTORY_INTEGRATION_WRITTEN")
PY
