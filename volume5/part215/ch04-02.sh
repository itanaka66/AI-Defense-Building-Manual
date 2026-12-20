# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 215 — Chapter 4: Handling Anomalies
# Section: 4.2 Judging the Installation State
# Run on: LXC401
# Script 2 of chapter 4 in this part

PYTHONPATH=/usr/local/libexec/firewall-executor-test python3 - <<'PY'
import json
from types import SimpleNamespace
from unittest.mock import patch
import firewall_nftables as nft

established = {
    "rule": {
        "family": "inet", "table": "filter", "chain": "input",
        "expr": [
            {"match": {
                "op": "in",
                "left": {"ct": {"key": "state"}},
                "right": ["established", "related"]
            }},
            {"accept": None}
        ]
    }
}

valid_set = {
    "set": {
        "family": "inet", "table": "filter",
        "name": "dynamic_block_v4", "type": "ipv4_addr",
        "handle": 10, "flags": ["timeout"], "timeout": 900
    }
}

dynamic_rule = {
    "rule": {
        "family": "inet", "table": "filter", "chain": "input",
        "handle": 20, "comment": "ai-defense-dynamic-block",
        "expr": [
            {"match": {
                "op": "in",
                "left": {"payload": {"protocol": "ip", "field": "saddr"}},
                "right": "@dynamic_block_v4"
            }},
            {"drop": None}
        ]
    }
}

cases = [
    ("CLEAN_ABSENT", [], [established], "OK_ABSENT"),
    ("INVALID_SET_FLAGS", [{ "set": {**valid_set["set"], "flags": ["interval"]}}], [established, dynamic_rule], "nft_dynamic_set_invalid"),
    ("INCOMPLETE_INSTALLATION", [valid_set], [established], "nft_installation_incomplete"),
    ("INVALID_RULE_ORDER", [valid_set], [established, dynamic_rule], "nft_dynamic_rule_order_invalid"),
    ("INVALID_CHAIN_JSON", [], None, "nft_output_invalid"),
]

passed = 0
for name, set_items, chain_items, expected in cases:
    responses = [
        SimpleNamespace(returncode=0, stdout=json.dumps({"nftables": set_items}), stderr=""),
        SimpleNamespace(returncode=0, stdout=("{invalid" if chain_items is None else json.dumps({"nftables": chain_items})), stderr="")
    ]
    try:
        with patch.object(nft.subprocess, "run", side_effect=responses) as mocked:
            result = nft.inspect_installation_state()
        actual = "OK_ABSENT" if result == {
            "installed": False, "set_present": False,
            "rule_present": False, "rule_handle": None
        } else "UNEXPECTED_SUCCESS"
        calls = mocked.call_count
    except nft.FirewallError as exc:
        actual = str(exc)
        calls = mocked.call_count
    ok = actual == expected and calls == 2
    print(f"{name}: {'PASS' if ok else 'FAIL'} actual={actual} nft_calls={calls}")
    passed += int(ok)

print(f"RESULT: {passed}/{len(cases)} PASS")
print("REAL_NFTABLES_INVOKED: false")
PY
