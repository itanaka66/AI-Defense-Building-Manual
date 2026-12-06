cat > /opt/ai-defense-manager/app/main.py <<'PY'
from fastapi import FastAPI

from app.core.config import settings
from app.api.analysis import router as analysis_router

app = FastAPI(
    title=settings.app_name,
    description="Autonomous AI Cyber Defense Management API",
    version=settings.app_version,
)

app.include_router(analysis_router)


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": "ai-defense-manager",
        "version": settings.app_version,
    }
PY
