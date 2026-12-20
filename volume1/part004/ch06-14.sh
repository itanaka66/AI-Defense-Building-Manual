# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.4 Boundary-Value Tests for Each Validation Function
# Run on: security-core VM 220 (root)
# Script 14 of chapter 6 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

safe = module.safe_mitre

result = safe({
    "id": ["T1110"],
    "tactic": ["Credential Access"],
    "technique": ["Brute Force"],
    "unexpected": "SECRET_VALUE",
})

assert set(result) == {"id", "tactic", "technique"}
assert result["id"] == ["T1110"]
assert result["tactic"] == ["Credential Access"]
assert result["technique"] == ["Brute Force"]

many = [f"T{i}" for i in range(100)]
limited = safe({"id": many})

assert len(limited["id"]) == 32

assert safe("invalid") == {}
assert safe(None) == {}

print("MITRE KEY WHITELIST: PASS")
print("MITRE VALUE PRESERVATION: PASS")
print("MITRE LIST LIMIT: PASS")
print("INVALID INPUT REJECTION: PASS")
print("SAFE MITRE VALIDATION: PASS")
PY
