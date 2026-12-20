# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 2: Adding the Functions
# Section: 2.5 Judging Together
# Run on: LXC401
# Script 7 of chapter 2 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); import firewall_nftables as f; names=("_read_nft_ruleset_snapshot","_inspect_snapshot_set","_inspect_snapshot_chain","inspect_snapshot"); print("IMPORT_PASS"); print({n: callable(getattr(f,n,None)) for n in names})'
