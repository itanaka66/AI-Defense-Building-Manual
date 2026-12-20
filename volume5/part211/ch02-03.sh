# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 2: Stricter Read-Back
# Section: 2.2 Reading the Expiry
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 - <<'PY'
import importlib.util
from unittest.mock import patch

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

def check(raw, expected=None, error=None):
    with patch.object(m, "inspect_set", return_value=raw):
        try:
            result = m.inspect_block_details("8.8.8.8")
            assert error is None, f"expected {error}, got {result}"
            assert result == expected, (result, expected)
        except m.FirewallError as exc:
            assert error == str(exc), (str(exc), error)

check('{"nftables":[{"element":{"elem":{"val":"8.8.8.8","expires":25000}}}]}', {"present": True, "expires_ms": 25000})
check('{"nftables":[{"element":{"elem":{"val":"1.1.1.1","expires":25000}}}]}', {"present": False, "expires_ms": None})
check('{"nftables":[{"element":{"elem":{"val":"8.8.8.8"}}}]}', error="nft_expiry_unverifiable")
check('{"nftables":[{"element":{"elem":{"val":"8.8.8.8","expires":0}}}]}', error="nft_expiry_unverifiable")
check('{"nftables":[{"element":{"elem":{"val":"8.8.8.8","expires":25000}}},{"element":{"elem":{"val":"8.8.8.8","expires":20000}}}]}', error="nft_output_ambiguous")
check('{"nftables":[]}', {"present": False, "expires_ms": None})
check('{"nftables":', error="nft_output_invalid")
check('[]', error="nft_output_invalid")

print("JSON_NESTED_ELEMENT: PASS")
print("EXACT_IP_MATCH: PASS")
print("MISSING_EXPIRY_FAIL_CLOSED: PASS")
print("ZERO_EXPIRY_FAIL_CLOSED: PASS")
print("DUPLICATE_MATCH_FAIL_CLOSED: PASS")
print("ABSENT_ELEMENT: PASS")
print("INVALID_JSON_FAIL_CLOSED: PASS")
print("INVALID_ROOT_FAIL_CLOSED: PASS")
print("REAL_NFTABLES_INVOKED: false")
PY
