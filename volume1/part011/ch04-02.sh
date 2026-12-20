# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 11 — Chapter 4: A Minimal API
# Section: 4.1 main.py
# Run on: VM 230 ai-defense-manager (root)
# Script 2 of chapter 4 in this part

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
