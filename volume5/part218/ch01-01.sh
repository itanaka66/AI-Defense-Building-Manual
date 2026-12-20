# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 1: Counting the Production Expressions
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c 'import json,subprocess,collections; r=subprocess.run(["/usr/sbin/nft","-j","list","ruleset"],capture_output=True,text=True,timeout=10); assert r.returncode==0,r.stderr; d=json.loads(r.stdout); c=collections.Counter((x["rule"].get("family"),x["rule"].get("table"),x["rule"].get("chain")) for x in d["nftables"] if isinstance(x,dict) and isinstance(x.get("rule"),dict)); print("RULE_COUNTS",json.dumps([{"family":k[0],"table":k[1],"chain":k[2],"count":v} for k,v in sorted(c.items())],sort_keys=True)); print("RULE_COUNT_VALID",sum(c.values())==7)'
