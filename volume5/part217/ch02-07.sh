# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 217 — Chapter 2: Set and Chain Attributes
# Section: 2.2 Another Set with the Same Name
# Run on: LXC401
# Script 7 of chapter 2 in this part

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
cases = [
    [dict(base), dict(base, table="other")],
    [dict(base), dict(base, family="ip")],
]
for entries in cases:
    try:
        f._inspect_snapshot_set([{"set": x} for x in entries], "8.8.8.8")
    except f.FirewallError as exc:
        assert str(exc) == "nft_snapshot_set_ambiguous", str(exc)
    else:
        raise AssertionError("duplicate named set accepted")
print("DUPLICATE_NAMED_SET_FAIL_CLOSED_PASS", len(cases))
PY
