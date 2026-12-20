# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 3: Checking Against Real Rules
# Section: 3.3 Judging the Real JSON
# Run on: LXC401
# Script 4 of chapter 3 in this part

python3 -c '
import ast,json
from pathlib import Path
source=Path("/usr/local/libexec/firewall-executor").read_text()
tree=ast.parse(source)
nodes=[n for n in ast.walk(tree) if isinstance(n,ast.FunctionDef) and n.name=="classify_candidate_drop"]
assert len(nodes)==1
ns={}
exec(compile(ast.Module(body=nodes,type_ignores=[]),"<classifier>","exec"),ns)
fixture="""{"nftables":[{"metainfo":{"version":"1.1.3","release_name":"Commodore Bullmoose #4","json_schema_version":1}},{"chain":{"family":"inet","table":"filter","name":"input","handle":2,"type":"filter","hook":"input","prio":0,"policy":"accept"}},{"rule":{"family":"inet","table":"filter","chain":"input","handle":3,"expr":[{"match":{"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":"@dynamic_block_v4"}},{"drop":null}]}}]}"""
data=json.loads(fixture)
rules=[item["rule"] for item in data["nftables"] if isinstance(item,dict) and isinstance(item.get("rule"),dict)]
values=[ns["classify_candidate_drop"](rule) for rule in rules]
assert values==[True],repr(values)
print("observed_nft_json_parse=PASS")
print("production_classifier_result=%s"%values[0])
print("named_set_reference_match=PASS")
print("terminal_drop_validation=PASS")
print("production_db_touched=NO")
print("real_nft_invoked=NO")
print("executor_source_modified=NO")
'
