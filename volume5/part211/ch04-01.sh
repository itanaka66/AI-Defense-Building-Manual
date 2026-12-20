# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 4: Checking Weaknesses in the Judgment
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 - <<'PY'
import importlib.util
import json
from types import SimpleNamespace
from unittest.mock import patch

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

set_json = {"nftables": [{"set": {
    "family": "inet", "table": "filter", "name": "dynamic_block_v4"
}}]}

def run_case(rule):
    chain_json = {"nftables": [
        {"chain": {"family": "inet", "table": "filter", "name": "input", "handle": 1}},
        {"rule": {
            "family": "inet", "table": "filter", "chain": "input",
            "handle": 6,
            "expr": [{"match": {"left": {"ct": {"key": "state"}}, "right": ["established", "related"]}}, {"accept": None}]
        }},
        {"rule": rule},
    ]}
    outputs = [json.dumps(set_json), json.dumps(chain_json)]
    def mocked_run(*args, **kwargs):
        return SimpleNamespace(returncode=0, stdout=outputs.pop(0), stderr="")
    with patch.object(m.subprocess, "run", side_effect=mocked_run):
        return m.inspect_installation_state()

for label, rule in (
    ("FAKE_COMMENT", {
        "family": "inet", "table": "filter", "chain": "input",
        "handle": 20, "comment": "ai-defense-dynamic-block",
        "expr": [{"accept": None}]
    }),
    ("LATE_RULE", {
        "family": "inet", "table": "filter", "chain": "input",
        "handle": 20, "comment": "ai-defense-dynamic-block",
        "expr": [{"match": {"left": {"payload": {"protocol": "ip", "field": "saddr"}}, "right": {"set": ["@dynamic_block_v4"]}}}, {"drop": None}]
    }),
):
    result = run_case(rule)
    print(label + "_CURRENTLY_ACCEPTED:", result["installed"])

print("REAL_NFTABLES_INVOKED: false")
PY
