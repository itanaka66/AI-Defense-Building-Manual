# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 1: Counting the Production Expressions
# Run on: LXC401
# Script 3 of chapter 1 in this part

python3 -c 'import json,subprocess,collections; r=subprocess.run(["/usr/sbin/nft","-j","list","ruleset"],capture_output=True,text=True,timeout=10); assert r.returncode==0,r.stderr; d=json.loads(r.stdout); c=collections.Counter(); print("RULE_EXPRESSION_TYPES"); [(c.update(e.keys())) for x in d["nftables"] if isinstance(x,dict) and isinstance(x.get("rule"),dict) for e in x["rule"].get("expr",[]) if isinstance(e,dict)]; print(json.dumps(dict(sorted(c.items())),sort_keys=True)); print("RULE_EXPRESSION_TYPE_SCAN_PASS")'
