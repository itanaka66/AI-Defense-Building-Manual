# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 5: Unicode Format Characters and Timestamp Length
# Section: 5.2 Checking the Current Behavior
# Run on: security-core VM 220 (root)
# Script 4 of chapter 5 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

print("=== TIMESTAMP ===")
for value in (
    "2026-11-18T12:00:00+09:00",
    "2026-11-18T03:00:00Z",
    "invalid",
    "9" * 10000,
):
    try:
        result = module.parse_timestamp(value)
        print(f"accepted: length={len(value)}")
    except Exception as error:
        print(f"rejected: length={len(value)}, error={type(error).__name__}")

print()
print("=== TEXT ===")
for value in (
    "normal text",
    "line1\nline2",
    "日本語テスト",
    "zero\u200bwidth",
    "bidi\u202econtrol",
):
    result = module.safe_text(value)
    print(f"input={value!r} output={result!r}")

print()
print("=== IP ===")
for value in ("192.0.2.1", " 192.0.2.1 ", "2001:db8::1"):
    print(f"{value!r} -> {module.safe_ip(value)!r}")
PY
