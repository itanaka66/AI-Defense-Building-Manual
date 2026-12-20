# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 2: Checking the Shape of Elements
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

base = {
    "family": "inet", "table": "filter", "name": f.SET,
    "type": "ipv4_addr", "handle": 10,
    "flags": ["timeout"], "timeout": f.MAX_TTL,
}

def check(elements, expected):
    items = [{"set": {**base, "elem": elements}}]
    try:
        result = f._inspect_snapshot_set(items, "8.8.8.8")
        if not expected:
            assert result["set_present"] is True
            return
    except f.FirewallError:
        if expected:
            return
    raise AssertionError(f"unexpected result: expected_error={expected}, elements={elements!r}")

check([{"elem": {"val": "8.8.8.8", "expires": 30}}], False)
check([{"elem": {"val": "1.1.1.1", "expires": 30}}], False)
for element in (
    {"val": "2001:4860:4860::8888", "expires": 30},
    {"val": "192.168.001.1", "expires": 30},
    {"val": "not-an-ip", "expires": 30},
    {"val": "1.1.1.1", "expires": True},
    {"val": "1.1.1.1", "expires": -1},
    {"val": "1.1.1.1", "expires": 30, "extra": "x"},
    {"val": "1.1.1.1"},
):
    check([{"elem": element}], True)

print("VALID_ELEMENTS_PASS: 2")
print("INVALID_ELEMENTS_REJECTED: 7")
print("ELEMENT_VALIDATION_TEST_PASS")
PY
