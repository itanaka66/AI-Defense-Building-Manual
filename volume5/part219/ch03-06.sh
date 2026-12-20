# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 3: Checking Handles and References
# Run on: LXC401
# Script 6 of chapter 3 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

base = [
    {"table": {"family": "inet", "name": "filter", "handle": 3}},
    {"chain": {"family": "inet", "table": "filter", "name": "input", "handle": 1, "type": "filter", "hook": "input", "prio": 0, "policy": "drop"}},
    {"chain": {"family": "inet", "table": "filter", "name": "output", "handle": 2, "type": "filter", "hook": "output", "prio": 0, "policy": "accept"}},
    {"rule": {"family": "inet", "table": "filter", "chain": "input", "handle": 10, "expr": [{"match": {"op": "in", "left": {"ct": {"key": "state"}}, "right": ["established", "related"]}}, {"accept": None}]}},
]

def rejected(name, items, expected):
    try:
        f._inspect_snapshot_chain(items)
    except f.FirewallError as e:
        assert str(e) == expected, (name, str(e), expected)
        print(name + "_REJECT_PASS")
    else:
        raise AssertionError(name + "_NOT_REJECTED")

rejected("DUPLICATE_CHAIN_HANDLE", base + [
    {"chain": {"family": "inet", "table": "filter", "name": "other", "handle": 1}}
], "nft_snapshot_chain_identity_ambiguous")

rejected("DUPLICATE_RULE_HANDLE", base + [
    {"rule": {"family": "inet", "table": "filter", "chain": "input", "handle": 10, "expr": [{"accept": None}]}}
], "nft_snapshot_rule_handle_ambiguous")

rejected("MISSING_CHAIN_REFERENCE", base + [
    {"rule": {"family": "inet", "table": "filter", "chain": "missing", "handle": 11, "expr": [{"accept": None}]}}
], "nft_snapshot_rule_reference_invalid")

print("CHAIN_RULE_FIXTURE_TESTS_PASS")
PY
