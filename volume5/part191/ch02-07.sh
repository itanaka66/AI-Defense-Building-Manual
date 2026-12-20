# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 2: Building the Judgment
# Section: 2.4 Testing the Function Added to the Executor
# Run on: LXC401
# Script 7 of chapter 2 in this part

python3 -c '
import ast
from pathlib import Path
source=Path("/usr/local/libexec/firewall-executor").read_text()
tree=ast.parse(source)
matches=[node for node in ast.walk(tree) if isinstance(node, ast.FunctionDef) and node.name=="classify_candidate_drop"]
assert len(matches)==1, "classifier_not_unique"
module=ast.Module(body=[matches[0]], type_ignores=[])
ns={}
exec(compile(module, "<isolated-classifier>", "exec"), ns)
classify=ns["classify_candidate_drop"]
def rule(expr, family="inet", table="filter", chain="input"):
    return {"family":family,"table":table,"chain":chain,"expr":expr}
target={"match":{"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":"@dynamic_block_v4"}}
drop={"drop":None}
accept={"accept":None}
tests={
"target_then_drop":(rule([target,drop]),True),
"target_without_drop":(rule([target]),False),
"drop_without_target":(rule([drop]),False),
"ordinary_conntrack_drop":(rule([{"match":{"op":"in","left":{"ct":{"key":"state"}},"right":"invalid"}},drop]),False),
"ordinary_accept":(rule([{"match":{"op":"==","left":{"meta":{"key":"iifname"}},"right":"lo"}},accept]),False),
"wrong_family":(rule([target,drop],family="ip"),None),
"wrong_chain":(rule([target,drop],chain="forward"),None),
"anonymous_set":(rule([{"match":{"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":{"set":["192.0.2.1"]}}},drop]),False),
"wrong_source_field":(rule([{"match":{"op":"==","left":{"payload":{"protocol":"ip","field":"daddr"}},"right":"@dynamic_block_v4"}},drop]),False),
"unknown_statement":(rule([target,{"comment":"dynamic_block_v4"},drop]),None),
"early_accept":(rule([target,accept,drop]),None),
"multiple_verdicts":(rule([target,drop,drop]),None),
"malformed_expression":(rule([target,"drop"]),None),
"empty_expression":(rule([]),None),
"bad_match_schema":(rule([{"match":{"op":"==","left":{},"right":"@dynamic_block_v4","extra":1}},drop]),None),
}
for name,(item,expected) in tests.items():
    actual=classify(item)
    assert actual is expected, f"{name}: expected {expected!r}, got {actual!r}"
    print(name+"=PASS")
print("tests_passed=%d/%d"%(len(tests),len(tests)))
print("production_db_touched=NO")
print("real_nft_invoked=NO")
print("executor_source_modified=NO")
'
