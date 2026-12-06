cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.core.config import settings

for name in ("ollama_base_url", "ollama_url", "ollama_host", "ollama_model"):
    if hasattr(settings, name):
        print(f"{name}: {getattr(settings, name)}")
PY
