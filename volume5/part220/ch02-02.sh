# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 220 — Chapter 2: Abnormal Combinations
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 -c 'import sys; sys.path.insert(0,"/usr/local/libexec/firewall-executor-test"); from firewall_nftables import inspect_snapshot; import json; print(json.dumps(inspect_snapshot("8.8.8.8"), indent=2, ensure_ascii=True))'
