# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 4: Handling Anomalies
# Run on: LXC401
# Script 5 of chapter 4 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; items=[{"chain":{"family":"inet","table":"filter","name":"input"}},{"rule":{"family":"inet","table":"filter","chain":"input","handle":20,"comment":"ai-defense-dynamic-block","expr":[{"match":{"op":"in","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":"@dynamic_block_v4"}},{"drop":None}]}},{"rule":{"family":"inet","table":"filter","chain":"input","handle":10,"expr":[{"match":{"op":"in","left":{"ct":{"key":"state"}},"right":["established","related"]}},{"accept":None}]}}]; f._read_nft_ruleset_snapshot=lambda: {"items":items,"snapshot_id":"00000000-0000-4000-8000-000000000002","captured_at":"2026-12-19T00:00:00+00:00","raw_sha256":"1"*64}; exec("try:\n f.inspect_snapshot(\"8.8.8.8\")\n raise AssertionError(\"RULE_WITHOUT_SET_ACCEPTED\")\nexcept f.FirewallError as e:\n assert str(e)==\"nft_snapshot_installation_incomplete\",str(e)\n print(\"RULE_WITHOUT_SET_FAIL_CLOSED_PASS:\",e)")'
