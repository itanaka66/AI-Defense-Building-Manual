# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 2: Abnormal Combinations
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 - <<'PY'
import sys
from copy import deepcopy
from unittest.mock import patch

sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

ip = "8.8.8.8"

base = {
    "snapshot_id": "isolated-negative-fixture",
    "captured_at": "2026-12-19T00:00:00+00:00",
    "raw_sha256": "a" * 64,
    "items": [
        {"chain": {"family": "inet", "table": "filter", "name": "input", "handle": 10, "type": "filter", "hook": "input", "prio": 0, "policy": "drop"}},
        {"set": {"family": "inet", "table": "filter", "name": "dynamic_block_v4", "type": "ipv4_addr", "handle": 20, "flags": ["timeout"], "timeout": 900, "elem": [{"elem": {"val": ip, "expires": 120}}]}},
        {"rule": {"family": "inet", "table": "filter", "chain": "input", "handle": 30, "comment": "ai-defense-dynamic-block", "expr": [{"match": {"op": "in", "left": {"payload": {"protocol": "ip", "field": "saddr"}}, "right": "@dynamic_block_v4"}}, {"drop": None}]}},
        {"rule": {"family": "inet", "table": "filter", "chain": "input", "handle": 31, "expr": [{"match": {"op": "in", "left": {"ct": {"key": "state"}}, "right": ["established", "related"]}}, {"accept": None}]}}
    ]
}

def rejected(name, mutate, expected):
    fixture = deepcopy(base)
    mutate(fixture["items"])
    try:
        with patch.object(f, "_read_nft_ruleset_snapshot", return_value=fixture):
            f.inspect_snapshot(ip)
    except f.FirewallError as exc:
        assert str(exc) == expected, (name, str(exc), expected)
        print(name + "_PASS")
    else:
        raise AssertionError(name + "_NOT_REJECTED")

def set_only(items):
    items[:] = [x for x in items if not (isinstance(x.get("rule"), dict) and x["rule"].get("comment") == "ai-defense-dynamic-block")]

def rule_only(items):
    items[:] = [x for x in items if not (isinstance(x.get("set"), dict) and x["set"].get("name") == f.SET)]

def order_violation(items):
    items[2], items[3] = items[3], items[2]

def duplicate_element(items):
    items[1]["set"]["elem"].append(deepcopy(items[1]["set"]["elem"][0]))

rejected("SET_ONLY", set_only, "nft_snapshot_installation_incomplete")
rejected("RULE_ONLY", rule_only, "nft_snapshot_set_reference_invalid")
rejected("RULE_ORDER", order_violation, "nft_snapshot_rule_order_invalid")
rejected("DUPLICATE_TARGET_ELEMENT", duplicate_element, "nft_snapshot_element_ambiguous")

print("NEGATIVE_INTEGRATION_FIXTURES_PASS")
PY
