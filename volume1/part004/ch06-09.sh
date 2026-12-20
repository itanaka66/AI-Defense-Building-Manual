# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.3 Fixing the Control-Character Filter
# Run on: security-core VM 220 (root)
# Script 9 of chapter 6 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

value = (
    "alpha\nbeta\r\ngamma\tdelta"
    "\x00epsilon\x1f"
    "\x7f"
    "\x80"
    "\x9f"
    "omega"
)

result = module.safe_text(value)

print("OUTPUT REPR:", repr(result))

assert result == "alphabetagammadeltaepsilonomega", repr(result)

print("C0 CONTROL CHARACTERS: PASS")
print("DEL CHARACTER: PASS")
print("C1 CONTROL CHARACTERS: PASS")
print("CONTROL CHARACTER FILTER: PASS")
PY
