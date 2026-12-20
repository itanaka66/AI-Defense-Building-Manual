# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 1: Why the Analysis Fails
# Section: 1.2 Log and Connection Target
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.core.config import settings

for name in ("ollama_base_url", "ollama_url", "ollama_host", "ollama_model"):
    if hasattr(settings, name):
        print(f"{name}: {getattr(settings, name)}")
PY
