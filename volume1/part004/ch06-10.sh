# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.4 Boundary-Value Tests for Each Validation Function
# Run on: security-core VM 220 (root)
# Script 10 of chapter 6 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

assert module.safe_text("A" * 5000, 4096) == "A" * 4096
assert module.safe_text("  valid text  ") == "valid text"
assert module.safe_text(" \t\n ") is None
assert module.safe_text(None) is None
assert module.safe_text(12345) is None

print("MAXIMUM LENGTH: PASS")
print("WHITESPACE TRIMMING: PASS")
print("EMPTY STRING REJECTION: PASS")
print("NON-STRING REJECTION: PASS")
print("SAFE TEXT VALIDATION: PASS")
PY
