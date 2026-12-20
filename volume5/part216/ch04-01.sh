# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 4: Handling Anomalies
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; items=[{"chain":{"family":"inet","table":"filter","name":"input"}},{"rule":{"family":"inet","table":"filter","chain":"input","handle":10,"expr":[{"match":{"op":"in","left":{"ct":{"key":"state"}},"right":["established","related"]}},{"accept":None}]}},{"rule":{"family":"inet","table":"filter","chain":"input","handle":900,"comment":"ai-defense-dynamic-block","expr":[{"match":{"op":"in","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":"@dynamic_block_v4"}},{"drop":None}]}}]; exec("try:\n f._inspect_snapshot_chain(items)\n raise AssertionError(\"ORDER_VIOLATION_ACCEPTED\")\nexcept f.FirewallError as e:\n assert str(e) == \"nft_snapshot_rule_order_invalid\", str(e)\n print(\"RULE_ORDER_FAIL_CLOSED_PASS:\",e)")'
