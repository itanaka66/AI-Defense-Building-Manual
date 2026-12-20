# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 5: Boundary Values
# Run on: LXC401
# Script 1 of chapter 5 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec/firewall-executor-test")
import firewall_nftables as f

def chain(name, hook=None):
    x = {"family":"inet","table":"filter","name":name,"handle":1,
         "type":"filter","prio":0,"policy":"drop"}
    if hook:
        x["hook"] = hook
    return {"chain":x}

est = {"match":{"op":"in","left":{"ct":{"key":"state"}},
                "right":["established","related"]}}
base = [
    chain("input","input"), chain("forward","forward"), chain("output","output"),
    {"rule":{"family":"inet","table":"filter","chain":"input","handle":10,
             "expr":[est,{"accept":None}]}}
]

def run(match, accepted):
    items = base + [{"rule":{"family":"inet","table":"filter","chain":"input",
                             "handle":11,"expr":[{"match":match}]}}]
    try:
        f._inspect_snapshot_chain(items)
    except f.FirewallError as e:
        if accepted or str(e) != "nft_snapshot_match_unsupported":
            raise
    else:
        if not accepted:
            raise AssertionError("invalid match accepted: " + repr(match))

def prefix(addr, length):
    return {"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},
            "right":{"set":[{"prefix":{"addr":addr,"len":length}}]}}

for addr, length in [
    ("0.0.0.0",0), ("192.168.0.0",23), ("255.255.255.255",32)
]:
    run(prefix(addr,length), True)
print("PREFIX_BOUNDARY_ACCEPT_PASS 3")

for addr, length in [
    ("192.168.0.1",23), ("192.168.0.0",-1), ("192.168.0.0",33),
    ("2001:db8::",32), ("192.168.0.0",True)
]:
    run(prefix(addr,length), False)
print("PREFIX_BOUNDARY_REJECT_PASS 5")

def ports(values):
    return {"op":"==","left":{"payload":{"protocol":"tcp","field":"dport"}},
            "right":{"set":values}}

run(ports([1,65535]), True)
print("TCP_PORT_BOUNDARY_ACCEPT_PASS 1")

for values in [[],[0],[65536],[80,80],[True],[80,"443"],"80"]:
    run(ports(values), False)
print("TCP_PORT_BOUNDARY_REJECT_PASS 7")
PY
