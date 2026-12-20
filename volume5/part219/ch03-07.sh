# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 219 — Chapter 3: Checking Handles and References
# Run on: LXC401
# Script 7 of chapter 3 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

def reject(name, items, expected):
    try:
        f._inspect_snapshot_set(items, "8.8.8.8")
    except f.FirewallError as exc:
        assert str(exc) == expected, (name, str(exc), expected)
        print(name + "_REJECT_PASS")
    else:
        raise AssertionError(name + "_NOT_REJECTED")

def set_obj(name, handle):
    return {"set": {
        "family": "inet", "table": "filter", "name": name,
        "type": "ipv4_addr", "handle": handle,
        "flags": ["timeout"], "timeout": 900
    }}

reject("DUPLICATE_SET_HANDLE", [
    set_obj("dynamic_block_v4", 20),
    set_obj("other_set", 20),
], "nft_snapshot_set_identity_ambiguous")

reject("DUPLICATE_SET_NAME", [
    set_obj("dynamic_block_v4", 20),
    set_obj("dynamic_block_v4", 21),
], "nft_snapshot_set_identity_ambiguous")

valid = [
    {"chain": {"family": "inet", "table": "filter", "name": "input", "handle": 1, "type": "filter", "hook": "input", "prio": 0, "policy": "drop"}},
    {"chain": {"family": "inet", "table": "filter", "name": "output", "handle": 2, "type": "filter", "hook": "output", "prio": 0, "policy": "accept"}},
    {"rule": {"family": "inet", "table": "filter", "chain": "input", "handle": 10, "expr": [
        {"match": {"op": "in", "left": {"payload": {"protocol": "ip", "field": "saddr"}}, "right": "@dynamic_block_v4"}},
        {"drop": None}
    ], "comment": "ai-defense-dynamic-block"}},
    {"rule": {"family": "inet", "table": "filter", "chain": "input", "handle": 11, "expr": [
        {"match": {"op": "in", "left": {"ct": {"key": "state"}}, "right": ["established", "related"]}},
        {"accept": None}
    ]}},
]

try:
    f._inspect_snapshot_chain(valid)
except f.FirewallError as exc:
    assert str(exc) == "nft_snapshot_set_reference_invalid", str(exc)
    print("MISSING_SET_REFERENCE_REJECT_PASS")
else:
    raise AssertionError("MISSING_SET_REFERENCE_NOT_REJECTED")

print("SET_REFERENCE_FIXTURE_TESTS_PASS")
PY
