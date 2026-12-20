# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 217 — Chapter 2: Set and Chain Attributes
# Section: 2.2 Another Set with the Same Name
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

base = {
    "family": "inet", "table": "filter",
    "name": "dynamic_block_v4", "type": "ipv4_addr",
    "handle": 10, "flags": ["timeout"], "timeout": 900,
    "elem": [],
}
items = [{"set": dict(base)}]
result = f._inspect_snapshot_set(items, "8.8.8.8")
assert result["set_present"] is True
print("VALID_SET_PASS")

bad_cases = [
    {"type": "ipv6_addr"},
    {"flags": ["constant"]},
    {"timeout": 901},
    {"handle": 0},
    {"unexpected": True},
    {"family": "ip"},
    {"table": "other"},
    {"name": "other"},
]
for change in bad_cases:
    candidate = dict(base)
    candidate.update(change)
    try:
        f._inspect_snapshot_set([{"set": candidate}], "8.8.8.8")
    except f.FirewallError as exc:
        assert str(exc) == "nft_snapshot_set_invalid", str(exc)
    else:
        raise AssertionError("invalid set accepted: " + repr(change))

print("SET_ATTRIBUTE_FAIL_CLOSED_PASS", len(bad_cases))
PY
