# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 3: Checking Inside match
# Run on: LXC401
# Script 5 of chapter 3 in this part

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

def rule(expr, handle=10):
    return {"rule":{"family":"inet","table":"filter","chain":"input",
                    "handle":handle,"expr":expr}}

est = {"match":{"op":"in","left":{"ct":{"key":"state"}},
                "right":["established","related"]}}
base = [chain("input","input"), chain("forward","forward"),
        chain("output","output"), rule([est,{"accept":None}])]

valid = [
    {"op":"==","left":{"meta":{"key":"iifname"}},"right":"lo"},
    {"op":"in","left":{"ct":{"key":"state"}},"right":"invalid"},
    {"op":"in","left":{"ct":{"key":"state"}},"right":["established","related"]},
    {"op":"==","left":{"payload":{"protocol":"ip","field":"protocol"}},"right":"icmp"},
    {"op":"==","left":{"meta":{"key":"l4proto"}},"right":"ipv6-icmp"},
    {"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},
     "right":{"set":[{"prefix":{"addr":"192.168.0.0","len":23}}]}},
    {"op":"==","left":{"payload":{"protocol":"tcp","field":"dport"}},
     "right":{"set":[22,81]}},
    {"op":"==","left":{"payload":{"protocol":"tcp","field":"dport"}},
     "right":{"set":[25,80,443,465,587,993,4190]}},
]
for m in valid:
    f._inspect_snapshot_chain(base + [rule([{"match":m}])])
print("REAL_MATCH_SHAPES_PASS", len(valid))

invalid = [
    {"op":"!=","left":{"meta":{"key":"iifname"}},"right":"lo"},
    {"op":"==","left":{"meta":{"key":"unknown"}},"right":"lo"},
    {"op":"==","left":{"payload":{"protocol":"ip","field":"saddr","extra":1}},
     "right":"8.8.8.8"},
    {"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},
     "right":{"set":[{"prefix":{"addr":"192.168.0.1","len":33}}]}},
    {"op":"==","left":{"payload":{"protocol":"tcp","field":"dport"}},
     "right":{"set":[0,65536]}},
    {"op":"==","left":{"payload":{"protocol":"tcp","field":"dport"}},
     "right":{"set":[80,80]}},
    {"op":"==","left":{"ct":{"key":"state"}},"right":"invalid"},
    {"op":"==","left":{"meta":{"key":"iifname"}},"right":"lo","extra":True},
]
for m in invalid:
    try:
        f._inspect_snapshot_chain(base + [rule([{"match":m}])])
    except f.FirewallError as exc:
        assert str(exc) == "nft_snapshot_match_unsupported", str(exc)
    else:
        raise AssertionError("invalid match accepted: " + repr(m))
print("INVALID_MATCH_REJECT_PASS", len(invalid))
PY
