# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 5: Unicode Format Characters and Timestamp Length
# Section: 5.5 Regression Tests
# Run on: security-core VM 220 (root)
# Script 10 of chapter 5 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

print("=== TIMESTAMP TEST ===")
timestamp_cases = [
    ("valid JST", "2026-11-18T12:00:00+09:00", True),
    ("valid UTC", "2026-11-18T03:00:00Z", True),
    ("empty", "", False),
    ("invalid", "invalid", False),
    ("over limit", "9" * 65, False),
]

for name, value, expected in timestamp_cases:
    try:
        module.parse_timestamp(value)
        actual = True
    except (ValueError, TypeError):
        actual = False

    print(f"{name}: {'PASS' if actual == expected else 'FAIL'}")

print()
print("=== SAFE TEXT TEST ===")
text_cases = [
    ("Japanese", "日本語テスト", "日本語テスト"),
    ("newline", "line1\nline2", "line1line2"),
    ("zero width", "zero\u200bwidth", "zerowidth"),
    ("bidi control", "bidi\u202econtrol", "bidicontrol"),
    ("emoji", "安全🔐テスト", "安全🔐テスト"),
]

for name, value, expected in text_cases:
    actual = module.safe_text(value)
    print(f"{name}: {'PASS' if actual == expected else 'FAIL'}")
    if actual != expected:
        print(f"  expected={expected!r}")
        print(f"  actual  ={actual!r}")
PY
