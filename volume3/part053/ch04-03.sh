# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 4: Testing the Masking Step
# Section: 4.3 Testing with Synthetic Data (14 Cases)
# Run on: VM 230
# Script 3 of chapter 4 in this part

echo "===== VM230: EVENT SANITIZER SYNTHETIC TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_event_summary

tests = [
    ("bearer_token", "Authorization Bearer abc.def-123"),
    ("password_assignment", "password=hunter2"),
    ("api_key_assignment", "api_key: secret-value"),
    ("aws_key", "AKIA1234567890ABCDEF"),
    ("github_key", "ghp_" + "A" * 30),
    ("openai_key", "sk-" + "B" * 30),
    ("email", "contact user@example.com"),
    ("ipv4", "connection from 203.0.113.10"),
    ("ipv6", "connection from 2001:db8::1"),
    ("control_chars", "alpha\x00beta\ncharlie"),
    ("length_limit", "A" * 600),
    ("empty_string", ""),
    ("non_string", None),
    ("normal_text", "Wazuh authentication failure detected"),
]

checks = {}

for name, value in tests:
    try:
        result = sanitize_event_summary(value)

        if name in {
            "bearer_token", "password_assignment", "api_key_assignment",
            "aws_key", "github_key", "openai_key"
        }:
            passed = "[REDACTED_SECRET]" in result

        elif name == "email":
            passed = "[REDACTED_EMAIL]" in result

        elif name in {"ipv4", "ipv6"}:
            passed = "[REDACTED_IP]" in result

        elif name == "control_chars":
            passed = "\x00" not in result and "\n" not in result

        elif name == "length_limit":
            passed = len(result) <= 512

        elif name in {"empty_string", "non_string"}:
            passed = result == "[REDACTED_EVENT]"

        elif name == "normal_text":
            passed = result == value

        else:
            passed = False

        checks[name] = passed
        print(f"{name}={'PASS' if passed else 'FAIL'}")

    except Exception as exc:
        checks[name] = False
        print(f"{name}=ERROR ({type(exc).__name__})")

print()
print(f"TESTS_TOTAL={len(checks)}")
print(f"TESTS_PASSED={sum(checks.values())}")
print(f"TESTS_FAILED={len(checks) - sum(checks.values())}")
print("TEST_INPUT_VALUES_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
