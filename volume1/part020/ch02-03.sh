# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 2: Adding an Instruction About Confidence
# Section: 2.2 Checking with the Fixed Instructions
# Run on: ai-defense-manager VM 230 (root)
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import httpx, json
from app.services.ai_analysis import SYSTEM_PROMPT
from app.schemas.analysis_proposal import AIAnalysisProposal

payload = {
    "model": "qwen3:8b",
    "stream": False,
    "think": False,
    "format": AIAnalysisProposal.model_json_schema(),
    "messages": [
        {"role": "system", "content": SYSTEM_PROMPT},
        {"role": "user", "content": "Return a valid harmless test proposal. Use event ID 11111111-1111-4111-8111-111111111111. Choose no_action and provide all required fields."}
    ]
}

try:
    r = httpx.post("http://192.168.0.180:11434/api/chat", json=payload, timeout=180)
    print("HTTP_STATUS:", r.status_code)
    r.raise_for_status()
    content = r.json()["message"]["content"]
    print("MODEL_RESPONSE:", content)
    proposal = AIAnalysisProposal.model_validate_json(content)
    print("SCHEMA_VALIDATION: OK")
    print("CONFIDENCE:", proposal.confidence)
except Exception as e:
    print("ERROR:", type(e).__name__, str(e))
PY
