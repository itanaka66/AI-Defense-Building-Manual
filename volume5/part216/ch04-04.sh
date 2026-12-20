# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 4: Handling Anomalies
# Run on: LXC401
# Script 4 of chapter 4 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; items=[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","handle":5,"flags":["timeout"],"timeout":900,"elem":[]}},{"chain":{"family":"inet","table":"filter","name":"input"}},{"rule":{"family":"inet","table":"filter","chain":"input","handle":10,"expr":[{"match":{"op":"in","left":{"ct":{"key":"state"}},"right":["established","related"]}},{"accept":None}]}}]; f._read_nft_ruleset_snapshot=lambda: {"items":items,"snapshot_id":"00000000-0000-4000-8000-000000000001","captured_at":"2026-12-19T00:00:00+00:00","raw_sha256":"0"*64}; exec("try:\n f.inspect_snapshot(\"8.8.8.8\")\n raise AssertionError(\"SET_WITHOUT_RULE_ACCEPTED\")\nexcept f.FirewallError as e:\n assert str(e)==\"nft_snapshot_installation_incomplete\",str(e)\n print(\"SET_WITHOUT_RULE_FAIL_CLOSED_PASS:\",e)")'
