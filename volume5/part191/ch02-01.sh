# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 2: Building the Judgment
# Section: 2.1 Trying It on Its Own
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 -c '
def classify(rule):
    if not isinstance(rule, dict):
        return None
    expr = rule.get("expr")
    if not isinstance(expr, list) or not expr:
        return None
    has_target = False
    has_drop = False
    for item in expr:
        if not isinstance(item, dict) or len(item) != 1:
            return None
        if "match" in item:
            m = item["match"]
            if not isinstance(m, dict) or set(m) != {"op","left","right"} or not isinstance(m["left"], dict):
                return None
            left = m["left"]
            payload = left.get("payload")
            if payload is not None and not isinstance(payload, dict):
                return None
            if payload == {"protocol":"ip","field":"saddr"} and m["right"] == "@dynamic_block_v4":
                if m["op"] not in ("==","in"):
                    return None
                has_target = True
        elif "drop" in item:
            if item["drop"] is not None:
                return None
            has_drop = True
        else:
            return None
    return bool(has_target and has_drop)
def rule(*expr):
    return {"family":"inet","table":"filter","chain":"input","expr":list(expr)}
match = {"match":{"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":"@dynamic_block_v4"}}
drop = {"drop":None}
cases = {
    "target_and_drop":(rule(match,drop),True),
    "target_without_drop":(rule(match),False),
    "drop_without_target":(rule(drop),False),
    "anonymous_set_and_drop":(rule({"match":{"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":{"set":["@dynamic_block_v4"]}}},drop),False),
    "comment_text_and_drop":(rule({"comment":"@dynamic_block_v4"},drop),None),
    "wrong_source_field":(rule({"match":{"op":"==","left":{"payload":{"protocol":"tcp","field":"dport"}},"right":"@dynamic_block_v4"}},drop),False),
    "malformed_expr":({"expr":"invalid"},None),
    "malformed_statement":(rule({"unexpected":None}),None)
}
for name,(sample,expected) in cases.items():
    actual=classify(sample)
    assert actual is expected,(name,actual,expected)
    print(name+"=PASS")
print("production_db_touched=NO")
print("real_nft_invoked=NO")
print("executor_source_modified=NO")
'
