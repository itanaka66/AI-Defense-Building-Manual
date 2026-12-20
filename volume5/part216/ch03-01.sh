# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 3: Checking with Synthetic JSON
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; items=[{"metainfo":{"version":"test"}},{"chain":{"family":"inet","table":"filter","name":"input"}},{"rule":{"family":"inet","table":"filter","chain":"input","handle":10,"expr":[{"match":{"op":"in","left":{"ct":{"key":"state"}},"right":["established","related"]}},{"accept":None}]}}]; s=f._inspect_snapshot_set(items,"8.8.8.8"); c=f._inspect_snapshot_chain(items); assert s["set_present"] is False and s["membership"] is False; assert c["rule_present"] is False and c["established_position"] == 2; print("SYNTHETIC_BASELINE_PASS"); print("SET:",s); print("CHAIN:",c)'
