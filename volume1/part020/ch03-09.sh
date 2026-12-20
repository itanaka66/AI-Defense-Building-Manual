# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.4 Tests for Masking
# Run on: ai-defense-manager VM 230 (root)
# Script 9 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_event_summary

tests = {
    "bearer": ("Bearer abc.def_123", "[REDACTED_SECRET]"),
    "password": ("password='my secret value'", "[REDACTED_SECRET]"),
    "api_key": ("api_key=example-secret-123", "[REDACTED_SECRET]"),
    "aws": ("AKIAIOSFODNN7EXAMPLE", "[REDACTED_SECRET]"),
    "github": ("ghp_abcdefghijklmnopqrstuvwxyz123456", "[REDACTED_SECRET]"),
    "openai": ("sk-abcdefghijklmnopqrstuvwxyz123456", "[REDACTED_SECRET]"),
    "email": ("user@example.com", "[REDACTED_EMAIL]"),
    "ipv4": ("source=203.0.113.10", "[REDACTED_IP]"),
    "ipv6": ("source=2001:db8::1", "[REDACTED_IP]"),
}

for name, (source, expected) in tests.items():
    result = sanitize_event_summary(source)
    assert expected in result, (name, result)
    assert source not in result, (name, result)
    print(f"{name}: OK -> {result}")

normal = "Multiple authentication failures detected"
assert sanitize_event_summary(normal) == normal
print("normal_text: OK")

assert sanitize_event_summary(None) == "[REDACTED_EVENT]"
print("invalid_input: OK")

control = sanitize_event_summary("event\x00summary")
assert "\x00" not in control
print("control_characters: OK")

print("SANITIZER_TESTS: ALL PASSED")
PY
