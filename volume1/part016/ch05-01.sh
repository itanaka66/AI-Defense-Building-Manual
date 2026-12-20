# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 16 — Chapter 5: Checking Wazuh → Ollama → AI Analysis
# Section: 5.1 Is the Model There?
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 5 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import json
import urllib.request
from app.core.config import settings

url = str(settings.ollama_base_url).rstrip("/") + "/api/tags"
try:
    with urllib.request.urlopen(url, timeout=10) as response:
        data = json.load(response)
    models = [m.get("name") for m in data.get("models", [])]
    print("OLLAMA_STATUS: OK")
    print("AVAILABLE_MODELS:")
    for model in models:
        print(" -", model)
    print("QWEN3_8B_AVAILABLE:", any(
        name == "qwen3:8b" or name.startswith("qwen3:8b-")
        for name in models
    ))
except Exception as exc:
    print("OLLAMA_CHECK_FAILED:", type(exc).__name__, str(exc))
    raise SystemExit(1)
PY
