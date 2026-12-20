# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 4: The prefix Container
# Run on: LXC401
# Script 4 of chapter 4 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

def c(name, hook=None):
    x = {"family":"inet","table":"filter","name":name,"handle":1,
         "type":"filter","prio":0,"policy":"drop"}
    if hook:
        x["hook"] = hook
    return {"chain":x}

est = {"match":{"op":"in","left":{"ct":{"key":"state"}},
                "right":["established","related"]}}
base = [c("input","input"), c("forward","forward"), c("output","output"),
        {"rule":{"family":"inet","table":"filter","chain":"input",
                 "handle":10,"expr":[est,{"accept":None}]}}]

def check(match, expected):
    items = base + [{"rule":{"family":"inet","table":"filter","chain":"input",
                             "handle":11,"expr":[{"match":match}]}}]
    try:
        f._inspect_snapshot_chain(items)
    except f.FirewallError as e:
        if expected is None or str(e) != expected:
            raise
    else:
        if expected is not None:
            raise AssertionError("expected rejection: " + expected)

left = {"payload":{"protocol":"ip","field":"saddr"}}
check({"op":"==","left":left,
       "right":{"set":[{"prefix":{"addr":"192.168.0.0","len":23}}]}}, None)
check({"op":"==","left":left,
       "right":{"set":[{"prefix":{"addr":"192.168.0.0","len":23},"extra":1}]}},
      "nft_snapshot_match_unsupported")
check({"op":"==","left":left,
       "right":{"set":[{"prefix":{"addr":"192.168.0.0","len":23}},
                       {"prefix":{"addr":"10.0.0.0","len":8}}]}},
      "nft_snapshot_match_unsupported")
print("PREFIX_CONTAINER_STRICTNESS_PASS")
PY
