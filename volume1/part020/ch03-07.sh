# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.3 Moving It to a Common Module
# Run on: ai-defense-manager VM 230 (root)
# Script 7 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

base = Path("/opt/ai-defense-manager/app/services")
ai_path = base / "ai_analysis.py"
history_path = base / "analysis_history.py"
sanitizer_path = base / "event_sanitizer.py"

ai = ai_path.read_text()
history = history_path.read_text()

start = ai.index("def _sanitize_event_summary(value: str) -> str:")
end = ai.index("\n\nclass AIAnalysisError", start)

function = ai[start:end]
function = function.replace(
    "def _sanitize_event_summary(value: str) -> str:",
    "def sanitize_event_summary(value: str) -> str:",
    1,
)
function = function.replace(
    "before LLM submission.",
    "before storage or LLM submission.",
    1,
)

assert ai.count("_sanitize_event_summary(event.event_summary)") == 1
assert history.count("                    event.event_summary,") == 1
assert not sanitizer_path.exists()

sanitizer_path.write_text(
    '"""Shared sanitization for security event summaries."""\n\n'
    + function
    + "\n"
)

ai = ai[:start] + ai[end + 2:]
ai = ai.replace(
    "from app.schemas.analysis import AIAnalysisRequest",
    "from app.services.event_sanitizer import sanitize_event_summary\n"
    "from app.schemas.analysis import AIAnalysisRequest",
    1,
)
ai = ai.replace(
    "_sanitize_event_summary(event.event_summary)",
    "sanitize_event_summary(event.event_summary)",
    1,
)

history = history.replace(
    "from uuid import uuid4",
    "from uuid import uuid4\n\n"
    "from app.services.event_sanitizer import sanitize_event_summary",
    1,
)
history = history.replace(
    "                    event.event_summary,",
    "                    sanitize_event_summary(event.event_summary),",
    1,
)

ai_path.write_text(ai)
history_path.write_text(history)

print("SANITIZER_MODULE_CREATED: OK")
print("LLM_SANITIZATION_CONNECTED: OK")
print("SQLITE_SANITIZATION_CONNECTED: OK")
PY
