# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 1: A Normal Combination
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 - <<'PY'
import sys
from unittest.mock import patch

sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

ip = "8.8.8.8"

snapshot = {
    "snapshot_id": "isolated-positive-fixture",
    "captured_at": "2026-12-19T00:00:00+00:00",
    "raw_sha256": "a" * 64,
    "items": [
        {"chain": {
            "family": "inet", "table": "filter", "name": "input",
            "handle": 10, "type": "filter", "hook": "input",
            "prio": 0, "policy": "drop"
        }},
        {"set": {
            "family": "inet", "table": "filter",
            "name": "dynamic_block_v4", "type": "ipv4_addr",
            "handle": 20, "flags": ["timeout"], "timeout": 900,
            "elem": [{"elem": {"val": ip, "expires": 120}}]
        }},
        {"rule": {
            "family": "inet", "table": "filter", "chain": "input",
            "handle": 30, "comment": "ai-defense-dynamic-block",
            "expr": [
                {"match": {
                    "op": "in",
                    "left": {"payload": {"protocol": "ip", "field": "saddr"}},
                    "right": "@dynamic_block_v4"
                }},
                {"drop": None}
            ]
        }},
        {"rule": {
            "family": "inet", "table": "filter", "chain": "input",
            "handle": 31,
            "expr": [
                {"match": {
                    "op": "in",
                    "left": {"ct": {"key": "state"}},
                    "right": ["established", "related"]
                }},
                {"accept": None}
            ]
        }}
    ]
}

with patch.object(f, "_read_nft_ruleset_snapshot", return_value=snapshot):
    result = f.inspect_snapshot(ip)

assert result["installed"] is True
assert result["set_present"] is True
assert result["rule_present"] is True
assert result["membership"] is True
assert result["remaining_seconds"] == 120
assert result["rule_ruleset_array_position"] < result["established_ruleset_array_position"]
assert result["effective_blocked"] is None
assert result["mutated"] is False

print("POSITIVE_INSTALLED_FIXTURE_PASS")
print("MEMBERSHIP_PASS")
print("TTL_PASS")
print("RULE_ORDER_PASS")
print("FAIL_CLOSED_EFFECTIVE_STATE_PASS")
print("NO_MUTATION_PASS")
PY
