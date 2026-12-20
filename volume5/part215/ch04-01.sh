# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 215 — Chapter 4: Handling Anomalies
# Section: 4.1 Reading Elements
# Run on: LXC401
# Script 1 of chapter 4 in this part

PYTHONPATH=/usr/local/libexec/firewall-executor-test python3 - <<'PY'
import json
from types import SimpleNamespace
from unittest.mock import patch
import firewall_nftables as nft

valid = {
    "nftables": [
        {"set": {
            "family": "inet",
            "table": "filter",
            "name": "dynamic_block_v4",
            "elem": []
        }}
    ]
}

cases = [
    ("INVALID_JSON", "{", "nft_output_invalid"),
    ("MISSING_SET", json.dumps({"nftables": []}), "dynamic_set_unavailable"),
    ("DUPLICATE_SET", json.dumps({"nftables": [valid["nftables"][0], valid["nftables"][0]]}), "nft_output_ambiguous"),
    ("MISSING_EXPIRY", json.dumps({"nftables": [{"set": {**valid["nftables"][0]["set"], "elem": [{"elem": {"val": "8.8.8.8"}}]}}]}), "nft_expiry_unverifiable"),
    ("DUPLICATE_TARGET", json.dumps({"nftables": [{"set": {**valid["nftables"][0]["set"], "elem": [{"elem": {"val": "8.8.8.8", "expires": 30}}, {"elem": {"val": "8.8.8.8", "expires": 20}}]}}]}), "nft_output_ambiguous"),
]

passed = 0
for name, stdout, expected in cases:
    fake = SimpleNamespace(returncode=0, stdout=stdout, stderr="")
    try:
        with patch.object(nft.subprocess, "run", return_value=fake) as mocked:
            nft.inspect_block_details("8.8.8.8")
        actual = "NO_ERROR"
        calls = mocked.call_count
    except nft.FirewallError as exc:
        actual = str(exc)
        calls = mocked.call_count
    ok = actual == expected and calls == 1
    print(f"{name}: {'PASS' if ok else 'FAIL'} actual={actual} nft_calls={calls}")
    passed += int(ok)

print(f"RESULT: {passed}/{len(cases)} PASS")
print("REAL_NFTABLES_INVOKED: false")
PY
