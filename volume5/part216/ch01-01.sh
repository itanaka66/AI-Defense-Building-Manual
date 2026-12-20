# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 1: Checking the Shape of the Ruleset
# Run on: LXC401
# Script 1 of chapter 1 in this part

/usr/sbin/nft -j list ruleset | python3 -c 'import sys,json; d=json.load(sys.stdin); print("TOP_LEVEL:", sorted(d.keys())); print("NFTABLES_COUNT:", len(d.get("nftables",[]))); [print(json.dumps(x,ensure_ascii=True,separators=(",",":"))) for x in d.get("nftables",[]) if any(k in x for k in ("table","chain","set","rule"))]'
