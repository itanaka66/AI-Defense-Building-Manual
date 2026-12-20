# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.9 Masking Quoted Values to the End
# Run on: ai-defense-manager VM 230 (root)
# Script 17 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.services.ai_analysis import _sanitize_event_summary

cases = {
    'password="my secret phrase"': "[REDACTED_SECRET]",
    "password='another secret phrase'": "[REDACTED_SECRET]",
    "api_key=abc123": "[REDACTED_SECRET]",
    "password=hunter2": "[REDACTED_SECRET]",
}

for source, expected in cases.items():
    result = _sanitize_event_summary(source)
    assert result == expected, (
        f"FAIL source={source!r}, result={result!r}, expected={expected!r}"
    )
    print("EXACT_REDACTION: OK")

print("QUOTED_SECRET_TEST: ALL PASSED")
PY
