cat > /opt/ai-defense-manager/app/main.py <<'PY'
from fastapi import FastAPI

app = FastAPI(
    title="AI Defense Manager",
    description="Autonomous AI Cyber Defense Management API",
    version="0.1.0",
)


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": "ai-defense-manager",
        "version": "0.1.0",
    }
PY
