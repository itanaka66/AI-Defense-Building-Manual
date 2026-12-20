# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 2: An Allowlist of Expression Kinds
# Run on: LXC401
# Script 4 of chapter 2 in this part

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

assert f._inspect_snapshot_chain(base)["rule_present"] is False
print("BASELINE_PASS")

valid = [
    [{"match":{"op":"==","left":{"meta":{"key":"iifname"}},"right":"lo"}},{"accept":None}],
    [{"drop":None}],
    [{"match":{"op":"==","left":{"meta":{"key":"mark"}},"right":1}}],
]
for expr in valid:
    f._inspect_snapshot_chain(base + [rule("input",expr)])
print("ALLOWLIST_ACCEPT_PASS", len(valid))

invalid = [
    [{"vmap":{"key":{"meta":{"key":"l4proto"}},"data":"verdict"}}],
    [{"reject":None}],
    [{"match":None,"accept":None}],
    [{}],
    ["accept"],
]
for expr in invalid:
    try:
        f._inspect_snapshot_chain(base + [rule("input",expr)])
    except f.FirewallError as exc:
        assert str(exc) == "nft_snapshot_expression_unsupported", str(exc)
    else:
        raise AssertionError("unsupported expression accepted: " + repr(expr))
print("ALLOWLIST_REJECT_PASS", len(invalid))
PY
