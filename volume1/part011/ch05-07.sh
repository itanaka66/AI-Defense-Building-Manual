# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 5: Configuration Management
# Section: 5.3 Building It into main.py
# Run on: VM 230 ai-defense-manager (root)
# Script 7 of chapter 5 in this part

cat > /opt/ai-defense-manager/app/main.py <<'PY'
from fastapi import FastAPI

from app.core.config import settings

app = FastAPI(
    title=settings.app_name,
    description="Autonomous AI Cyber Defense Management API",
    version=settings.app_version,
)


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": "ai-defense-manager",
        "version": settings.app_version,
    }
PY
