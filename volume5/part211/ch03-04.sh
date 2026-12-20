# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 3: Judging the Installation State
# Section: 3.2 Adding the Judgment Function
# Run on: LXC401
# Script 4 of chapter 3 in this part

python3 - <<'PY'
import importlib.util
from unittest.mock import patch
import json

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

empty_chain = [{"chain": {"family": "inet", "table": "filter", "name": "input", "handle": 1}}]
set_entry = {"set": {"family": "inet", "table": "filter", "name": "dynamic_block_v4", "handle": 20}}
rule_entry = {"rule": {"family": "inet", "table": "filter", "chain": "input", "handle": 21, "comment": "ai-defense-dynamic-block", "expr": []}}

def run_case(set_items, chain_items, expected=None, error=None):
    responses = [set_items, chain_items]
    with patch.object(m, "_read_nft_json", side_effect=lambda *args: responses.pop(0)):
        try:
            result = m.inspect_installation_state()
            assert error is None, f"expected {error}, got {result}"
            assert result == expected, (result, expected)
        except m.FirewallError as exc:
            assert error == str(exc), (str(exc), error)

run_case([], empty_chain, {"installed": False, "set_present": False, "rule_present": False, "rule_handle": None})
run_case([set_entry], [rule_entry], {"installed": True, "set_present": True, "rule_present": True, "rule_handle": 21})
run_case([set_entry], empty_chain, error="nft_installation_incomplete")
run_case([], [rule_entry], error="nft_installation_incomplete")
run_case([set_entry, set_entry], [rule_entry], error="nft_installation_ambiguous")
run_case([set_entry], [rule_entry, rule_entry], error="nft_installation_ambiguous")

print("NOT_INSTALLED: PASS")
print("INSTALLED: PASS")
print("SET_ONLY_FAIL_CLOSED: PASS")
print("RULE_ONLY_FAIL_CLOSED: PASS")
print("DUPLICATE_SET_FAIL_CLOSED: PASS")
print("DUPLICATE_RULE_FAIL_CLOSED: PASS")
print("REAL_NFTABLES_INVOKED: false")
PY
