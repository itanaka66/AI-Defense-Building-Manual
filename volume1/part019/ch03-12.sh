# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.7 Tests for Masking
# Run on: ai-defense-manager VM 230 (root)
# Script 12 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.services.ai_analysis import _sanitize_event_summary

cases = [
    ("Bearer abc.def-123", "Bearer [REDACTED_SECRET]"),
    ("password=hunter2", "[REDACTED_SECRET]"),
    ('password="my secret phrase"', "[REDACTED_SECRET]"),
    ("api_key: sk-abcdefghijklmnopqrstuvwxyz123456", "[REDACTED_SECRET]"),
    ("AWS AKIA1234567890ABCDEF", "[REDACTED_SECRET]"),
    ("GitHub ghp_abcdefghijklmnopqrstuvwxyz123456", "[REDACTED_SECRET]"),
    ("user admin@example.com login", "[REDACTED_EMAIL]"),
    ("connection from 203.0.113.10", "[REDACTED_IP]"),
    ("connection from 2001:db8::1", "[REDACTED_IP]"),
]

for source, expected in cases:
    result = _sanitize_event_summary(source)
    assert expected in result, (source, result, expected)
    print("REDACTION_TEST: OK")

normal = "SSH authentication failed for invalid user"
assert _sanitize_event_summary(normal) == normal
print("NORMAL_EVENT_PRESERVATION: OK")

assert _sanitize_event_summary(None) == "[REDACTED_EVENT]"
print("INVALID_INPUT_FAILSAFE: OK")

print("SANITIZER_TESTS: ALL PASSED")
PY
