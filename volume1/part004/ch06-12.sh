# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.4 Boundary-Value Tests for Each Validation Function
# Run on: security-core VM 220 (root)
# Script 12 of chapter 6 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

safe = module.safe_ip

assert safe("192.0.2.10") == "192.0.2.10"
assert safe("2001:0db8:0000:0000:0000:0000:0000:0001") == "2001:db8::1"
assert safe("::1") == "::1"

assert safe("999.999.999.999") is None
assert safe("192.0.2.10/24") is None
assert safe("example.com") is None
assert safe("") is None
assert safe(None) is None
assert safe(12345) is None

print("IPV4 VALIDATION: PASS")
print("IPV6 NORMALIZATION: PASS")
print("INVALID IP REJECTION: PASS")
print("NON-IP INPUT REJECTION: PASS")
print("SAFE IP VALIDATION: PASS")
PY
