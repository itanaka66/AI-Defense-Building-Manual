# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 6: Comprehensive Tests for Sensitive Information and Input Validation
# Section: 6.4 Boundary-Value Tests for Each Validation Function
# Run on: security-core VM 220 (root)
# Script 13 of chapter 6 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

safe = module.safe_string_list

assert safe(["alpha", "beta"]) == ["alpha", "beta"]

items = [f"item-{i}" for i in range(100)]
result = safe(items, max_items=64)

assert len(result) == 64
assert result[0] == "item-0"
assert result[-1] == "item-63"

long_result = safe(["A" * 500], item_limit=256)
assert long_result == ["A" * 256]

assert safe("not-a-list") == []
assert safe(None) == []
assert safe([None, 123, "", "valid"]) == ["valid"]

print("NORMAL LIST: PASS")
print("MAXIMUM ITEM COUNT: PASS")
print("MAXIMUM ITEM LENGTH: PASS")
print("INVALID LIST REJECTION: PASS")
print("INVALID ELEMENT FILTERING: PASS")
print("SAFE STRING LIST VALIDATION: PASS")
PY
