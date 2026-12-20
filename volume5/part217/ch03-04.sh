# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 217 — Chapter 3: Checking Jump Targets
# Run on: LXC401
# Script 4 of chapter 3 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

def chain(name, hook=None):
    c = {"family":"inet","table":"filter","name":name,"handle":1,
         "type":"filter","prio":0,"policy":"drop"}
    if hook is not None:
        c["hook"] = hook
    return {"chain":c}

def rule(name, expr, handle=10):
    return {"rule":{"family":"inet","table":"filter","chain":name,
                    "handle":handle,"expr":expr}}

established = [{"match":{"op":"in","left":{"ct":{"key":"state"}},
                         "right":["established","related"]}},{"accept":None}]
base = [chain("input","input"), chain("forward","forward"),
        chain("output","output"), rule("input",established)]

result = f._inspect_snapshot_chain(base)
assert result["rule_present"] is False
print("BASELINE_PASS")

cases = [
    base + [rule("forward",[{"jump":{"target":"input"}}],11)],
    base + [rule("forward",[{"match":{"op":"==","left":{"meta":{"key":"nfproto"}},"right":"ipv4"}},
                            {"mangle":{"key":"mark","value":1}},
                            {"goto":{"target":"input"}}],12)],
    base + [chain("input_extra","input")],
]
expected = [
    "nft_snapshot_control_flow_unsupported",
    "nft_snapshot_control_flow_unsupported",
    "nft_snapshot_input_hook_ambiguous",
]
for items, error in zip(cases, expected):
    try:
        f._inspect_snapshot_chain(items)
    except f.FirewallError as exc:
        assert str(exc) == error, (str(exc), error)
    else:
        raise AssertionError("unsupported structure accepted: " + error)

print("CONTROL_FLOW_FAIL_CLOSED_PASS", len(cases))
PY
