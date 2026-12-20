# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.4 Boundary-Value Tests for Each Validation Function
# Run on: security-core VM 220 (root)
# Script 11 of chapter 6 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

safe = module.safe_integer

assert safe(0, 0, 16) == 0
assert safe(16, 0, 16) == 16
assert safe("12", 0, 16) == 12

assert safe(-1, 0, 16) is None
assert safe(17, 0, 16) is None
assert safe(True, 0, 16) is None
assert safe(False, 0, 16) is None

assert safe("1.5", 0, 16) is None
assert safe(" 12", 0, 16) is None
assert safe("+12", 0, 16) is None
assert safe("１２", 0, 16) is None
assert safe("9" * 21, 0, 16) is None
assert safe(None, 0, 16) is None

print("LOWER/UPPER BOUNDARY: PASS")
print("ASCII DECIMAL STRING: PASS")
print("NEGATIVE/OVERFLOW REJECTION: PASS")
print("BOOLEAN REJECTION: PASS")
print("INVALID STRING REJECTION: PASS")
print("SAFE INTEGER VALIDATION: PASS")
PY
