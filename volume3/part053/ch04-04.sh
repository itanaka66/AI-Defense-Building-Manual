# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 4: Testing the Masking Step
# Section: 4.4 Do the Original Values Remain? (10 Cases)
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== VM230: SANITIZER REDACTION COMPLETENESS TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_event_summary

cases = [
    ("bearer", "Bearer abc.def-123", "abc.def-123"),
    ("password", "password=hunter2", "hunter2"),
    ("quoted_secret", 'secret: "quoted-secret-value"', "quoted-secret-value"),
    ("api_key", "api_key=synthetic-api-key-123", "synthetic-api-key-123"),
    ("aws_key", "AKIA1234567890ABCDEF", "AKIA1234567890ABCDEF"),
    ("github_key", "ghp_" + "A" * 30, "ghp_" + "A" * 30),
    ("openai_key", "sk-" + "B" * 30, "sk-" + "B" * 30),
    ("email", "user@example.com", "user@example.com"),
    ("ipv4", "203.0.113.10", "203.0.113.10"),
    ("ipv6", "2001:db8::1", "2001:db8::1"),
]

failed = []

for name, source, secret in cases:
    result = sanitize_event_summary(source)
    marker = (
        "[REDACTED_SECRET]" if name in {
            "bearer", "password", "quoted_secret", "api_key",
            "aws_key", "github_key", "openai_key"
        }
        else "[REDACTED_EMAIL]" if name == "email"
        else "[REDACTED_IP]"
    )

    marker_present = marker in result
    original_absent = secret not in result
    passed = marker_present and original_absent

    print(
        f"{name}={'PASS' if passed else 'FAIL'} "
        f"marker={marker_present} original_absent={original_absent}"
    )

    if not passed:
        failed.append(name)

print()
print(f"TESTS_TOTAL={len(cases)}")
print(f"TESTS_FAILED={len(failed)}")
print(f"FAILED_CASE_NAMES={failed}")
print("SECRET_VALUES_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
