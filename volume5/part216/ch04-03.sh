# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 4: Handling Anomalies
# Run on: LXC401
# Script 3 of chapter 4 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; base={"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","handle":5,"flags":["timeout"],"timeout":900}; cases=[("missing_expiry",[{"elem":{"val":"8.8.8.8"}}],"nft_snapshot_expiry_invalid"),("negative_expiry",[{"elem":{"val":"8.8.8.8","expires":-1}}],"nft_snapshot_expiry_invalid"),("duplicate_target",[{"elem":{"val":"8.8.8.8","expires":30}},{"elem":{"val":"8.8.8.8","expires":20}}],"nft_snapshot_element_ambiguous")]; [(lambda name,elems,expected: (exec("try:\n f._inspect_snapshot_set([{\"set\":dict(base,elem=elems)}],\"8.8.8.8\")\n raise AssertionError(name+\"_ACCEPTED\")\nexcept f.FirewallError as e:\n assert str(e)==expected,(name,str(e))\n print(name+\"_FAIL_CLOSED_PASS:\",e)")))(*case) for case in cases]'
