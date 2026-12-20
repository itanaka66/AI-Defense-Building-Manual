# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 3: Checking Against Real Rules
# Section: 3.1 The Current Rules
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
import json,subprocess
from pathlib import Path
source=Path("/usr/local/libexec/firewall-executor").read_text()
import ast
tree=ast.parse(source)
nodes=[n for n in ast.walk(tree) if isinstance(n,ast.FunctionDef) and n.name=="classify_candidate_drop"]
assert len(nodes)==1
ns={}
exec(compile(ast.Module(body=nodes,type_ignores=[]),"<classifier>","exec"),ns)
result=subprocess.run(["/usr/sbin/nft","-j","list","chain","inet","filter","input"],capture_output=True,text=True,timeout=5,check=False)
assert result.returncode==0,result.stderr
data=json.loads(result.stdout)
assert isinstance(data,dict) and isinstance(data.get("nftables"),list)
rules=[item["rule"] for item in data["nftables"] if isinstance(item,dict) and isinstance(item.get("rule"),dict) and item["rule"].get("family")=="inet" and item["rule"].get("table")=="filter" and item["rule"].get("chain")=="input"]
values=[ns["classify_candidate_drop"](rule) for rule in rules]
print("input_rule_count=%d"%len(rules))
for index,(rule,value) in enumerate(zip(rules,values),1):
    print("rule_%d_handle=%s candidate=%s"%(index,rule.get("handle"),value))
print("candidate_drop_rule="+("null" if any(v is None for v in values) else str(any(values))))
print("firewall_mutated=NO")
print("production_db_touched=NO")
'
